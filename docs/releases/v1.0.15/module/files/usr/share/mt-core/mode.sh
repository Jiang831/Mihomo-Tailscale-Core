#!/bin/sh
set -eu
umask 077
D=/usr/share/mt-core
T=/tmp/mt-core
M=/etc/mt-openclash
V=$M/pair
C=/etc/openclash/core/clash_meta
S=/usr/share/openclash/openclash.sh
H=/etc/openclash/custom/openclash_custom_overwrite.sh
. "$D/common.sh"
digest(){ test -s "$1" && test ! -L "$1" && sha256sum "$1" | cut -d' ' -f1; }
check(){
 test -s "$1" && test ! -L "$1" && test "$(digest "$1")" = "$2"
}
remember(){
 h=$(digest "$1")
 test "${#h}" = 64
 if [ ! -e "$V/$h" ];then put "$1" "$V/$h";fi
 check "$V/$h" "$h"
}
identify(){
 now=$(digest "$C");sub=$(digest "$S")
 known=$(cat "$D/known")
 test "${#known}" = 64
 read -r stock base hook <"$V/current"
 check "$V/$stock" "$stock";check "$V/$base" "$base";check "$V/$hook" "$hook"
 core=changed;layer=changed
 if [ "$now" = "$known" ];then core=on;else
  check "$V/$known" "$known"
  if [ "$now" = "$stock" ];then core=off;fi
 fi
 if [ "$sub" = "$hook" ];then layer=on;elif [ "$sub" = "$base" ];then layer=off;fi
 mode=mixed
 if [ "$core" = "$layer" ];then mode=$core;fi
 if [ "$core" = changed ] || [ "$layer" = changed ];then mode=changed;fi
 if [ -d "$V/pending" ];then mode=pending;fi
}
J=$V/pending
case "$1" in
info)
 identify
 printf '%s %s %s %s%s\n' "$mode" "$core" "$layer" "$now" "$sub";exit;;
guard)
 cd "$J"
 echo $$ >guard.pid
 for i in $(seq 1 100);do
  test ! -f committed || exit 0
  [ ! -f abort ] || break
  sleep 1
 done
 if ! mkdir decision;then sleep 3;test ! -f committed || exit 0;fi
 trap 'state manual' EXIT
 sha256sum -c journal.sha
 read -r from orig to dest <changes
 for f in "$from" "$orig" "$to" "$dest";do check "$V/$f" "$f";done
 check "$C" "$from" || check "$C" "$to"
 check "$S" "$orig" || check "$S" "$dest"
 cfg=$(cat config.path)
 cmp -s "$cfg" runtime.old || cmp "$cfg" runtime.new
 cmp -s "$H" custom.old || cmp "$H" custom.new
 put runtime.old "$cfg"
 put custom.old "$H"
 put previous "$V/current"
 put "$V/$orig" "$S"
 if ! check "$C" "$from";then put "$V/$from" "$C";fi
 pid=$(pidof clash_meta || true)
 if [ -n "$pid" ] && ! cmp -s "$C" "/proc/$pid/exe";then kill -TERM "$pid";fi
 sleep 9
 cmp "$C" "/proc/$(pidof clash_meta)/exe"
 cfg=$(cat config.path);probe >rollback;cmp before rollback
 mv "$J" "$(mktemp -d "$V/failed.XXXXXX")/record"
 state rolledback;trap - EXIT;exit;;
enable|disable|reapply)
 test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
 exec 9>"$T/lock";flock -n 9
 identify
 test "$mode" != pending
 test "$now$sub" = "$2"
 case "$1:$mode" in disable:on|enable:off|reapply:mixed|reapply:changed) ;; *) exit 1;;esac
 state checking
 setsid "$D/mode.sh" worker "$@" </dev/null >"$T/mode.log" 2>&1 &
 exit;;
worker) ;;
*) exit 1;;
esac
trap 'state failed' EXIT
exec 7>>/tmp/lock/openclash_core.lock;flock -n 7
exec 8>>/tmp/lock/openclash_subs.lock;flock -n 8
! pgrep -x opkg >/dev/null || exit 1
test "$(readlink -f /etc/openclash/clash)" = "$C"
test "$(uname -m)" = x86_64
identify
test "$mode" != pending
test "$now$sub" = "$3"
test "$(df -k /overlay|awk 'END{print $4}')" -gt 400000
pid=$(pidof clash_meta)
cmp "$C" "/proc/$pid/exe"
cfg=$(tr '\000' '\n' <"/proc/$pid/cmdline"|awk 'p{print;exit} $0=="-f"{p=1}')
test "$(dirname "$cfg")" = /etc/openclash
test -f "$cfg"
ubus call service list '{"name":"openclash"}'|jsonfilter -e '@.openclash.instances.openclash.respawn.timeout'|grep -qx 5
W=$(mktemp -d "$T/pair.XXXXXX")
cd "$W"
raw=$(uci -q get openclash.config.config_path)
test "$(dirname "$raw")" = /etc/openclash/config
test "$(readlink -f "$cfg")" = "$cfg"
test "$(readlink -f "$raw")" != "$cfg"
test ! -L "$H";test -f "$H"
sha256sum "$raw" /etc/config/openclash /etc/config/network >fixed.sha
test -f "$raw"
cp -p "$cfg" runtime.old
chmod 600 runtime.old
cp -p "$H" custom.old
cp -p "$H" custom.new
ruby -ryaml -e 'x=YAML.load_file(ARGV[0],aliases:true);exit 1 unless (x["proxy-providers"]||{}).empty? && (x["rule-providers"]||{}).values.all?{|v| v["type"]=="inline" || File.file?(File.expand_path(v["path"].to_s,"/etc/openclash"))}' "$cfg"
remember "$C";remember "$S"
if [ "$2" = disable ];then
 to=$stock;dest=$base
else
 (cd "$M/providers";sha256sum -c files.sha;bash -n handler.sh)
 if [ "$core" = changed ];then stock=$now;fi
 if [ "$layer" != on ];then base=$sub;fi
 cp -p "$V/$base" sub
 if grep -q 'mt-openclash:\|/mt-openclash/providers' sub;then exit 1;fi
 lua "$D/adapt.lua" "$W" private
 check context ec53ca5785b55ca2e3a691b92202047fa45162a945be15c46653c10247398163
 bash -n sub.new
 chmod 755 sub.new
 remember sub.new;hook=$(digest sub.new)
 to=$known;dest=$hook
fi
check "$V/$to" "$to";check "$V/$dest" "$dest"
lua "$D/read.lua" elf "$V/$to"
ver=$("$V/$to" -v |awk 'NR==1{print $3}')
echo "$ver"|grep -Eq '^alpha-g[0-9a-f]{7,40}$'
trap 'rm -f "$W/runtime.old" "$W/runtime.new" "$W/custom.old" "$W/custom.new";state incompatible' EXIT
if [ "$2" = disable ];then
 n=$(ruby "$D/project.rb" mask runtime.old runtime.new)
 if [ "$n" -gt 0 ];then
  check "$H" 42066fe22e9961481bbcd11bee98211fde086fe9ff5188459534795572c47084
  test "$(tail -1 custom.old)" = 'exit 0'
  put custom.old "$V/custom.original"
  sed '$d' custom.old >custom.new
  printf '%s\n' 'ruby /usr/share/mt-core/project.rb reload "$1" >/dev/null 2>/dev/null || exit 1' 'exit 0' >>custom.new
  test "$(grep -c 'project.rb reload' custom.new)" = 1
  sh -n custom.new
  put custom.new "$V/custom.filtered"
  put runtime.old "$V/full.yaml"
  (cd "$V";sha256sum full.yaml >full.sha)
  chmod 600 "$V/full.yaml"
 fi
 delta=$((-n))
elif [ -f "$V/custom.filtered" ] && cmp -s custom.old "$V/custom.filtered";then
 check "$V/custom.original" 42066fe22e9961481bbcd11bee98211fde086fe9ff5188459534795572c47084
 cp -p "$V/custom.original" custom.new
 (cd "$V";sha256sum -c full.sha >/dev/null)
 delta=$(ruby "$D/project.rb" restore runtime.old runtime.new "$V")
else
 if grep -q 'project.rb reload' custom.old || [ -f "$V/full.yaml" ];then exit 1;fi
 cp -p runtime.old runtime.new
 delta=0
fi
chmod 600 runtime.new
if [ "$delta" = 0 ];then cmp runtime.old runtime.new;fi
if ! SAFE_PATHS=/usr/share/openclash:/etc/ssl "$V/$to" -t -d /etc/openclash -f "$W/runtime.new" >check.log 2>&1;then
 exit 1
fi
trap 'state failed' EXIT
probe >before
awk -v v="$ver" -v n="$delta" 'NR==1{$0=v} NR==2{$0=$0+n} {print}' before >expected
printf '%s\n' "$cfg" >config.path
echo "$now $sub $to $dest" >changes
echo "$stock $base $hook" >next
cp "$V/current" previous
sha256sum previous next changes config.path fixed.sha before expected runtime.old runtime.new custom.old custom.new >journal.sha
stage=$(mktemp -d "$V/job.XXXXXX")
cp previous next changes config.path fixed.sha before expected runtime.old runtime.new custom.old custom.new journal.sha "$stage/"
test ! -e "$J"
mv "$stage" "$J";cd "$J"
rm -f "$W/runtime.old" "$W/runtime.new" "$W/custom.old" "$W/custom.new"
setsid "$D/mode.sh" guard </dev/null >guard.log 2>&1 &
sleep 1
kill -0 "$(cat guard.pid)"
trap 'touch abort' EXIT
sha256sum -c journal.sha;sha256sum -c fixed.sha
check "$C" "$now";check "$S" "$sub";cmp "$C" "/proc/$pid/exe"
if pgrep -x opkg >/dev/null;then exit 1;fi
state switching
cmp "$cfg" runtime.old;cmp "$H" custom.old
put runtime.new "$cfg"
put custom.new "$H"
put "$V/$dest" "$S"
if [ "$now" != "$to" ] || ! cmp -s runtime.old runtime.new;then
 put "$V/$to" "$C";kill -TERM "$pid";sleep 9
fi
np=$(pidof clash_meta)
for i in 1 2;do
 cmp "$C" "/proc/$np/exe";check "$C" "$to";check "$S" "$dest"
 cmp "$cfg" runtime.new;cmp "$H" custom.new
 sha256sum -c fixed.sha;probe >after;cmp expected after;sleep 2
done
kill -0 "$(cat guard.pid)"
mkdir decision
put next "$V/current"
touch committed
trap - EXIT
# After commit only the active full snapshot is needed. No YAML in completed history.
rm -f runtime.old runtime.new custom.old custom.new
if [ "$2" != disable ] || [ "$delta" = 0 ];then
 rm -f "$V/full.sha" "$V/full.yaml" "$V/reload.yaml" "$V/custom.original" "$V/custom.filtered"
fi
sha256sum previous next changes config.path fixed.sha before expected >journal.sha
sleep 2
mv "$J" "$(mktemp -d "$V/completed.XXXXXX")/record"
state paired

