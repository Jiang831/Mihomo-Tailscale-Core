#!/bin/sh
set -eu
umask 077
D=/usr/share/mt-core
T=/tmp/mt-core
C=/etc/openclash/core/clash_meta
R=/root/mt-core-backups
repo=Jiang831/Mihomo-Tailscale-Core
name=clash-linux-amd64-v1.tar.gz
hash(){ sha256sum "$1" | cut -d' ' -f1; }
put(){ t=$(mktemp "$2.XXXXXX"); cp -p "$1" "$t"; cmp "$1" "$t"; mv -f "$t" "$2"; }
state(){
 printf '{"code":"%s","backup":"%s"}\n' "$1" "${backup:-}" > "$T/state.$$"
 mv "$T/state.$$" "$T/state"
}
probe(){
 for route in version proxies configs rules;do
  ruby -ryaml -e 'puts "Authorization: Bearer "+YAML.load_file(ARGV[0],aliases:true)["secret"].to_s' "$cfg" | curl -q -fsS --noproxy '*' -m 4 -H @- "http://127.0.0.1:9090/$route" -o "$T/response" || return 1
  lua "$D/read.lua" "$route" "$T/response" || return 1
  rm -f "$T/response"
 done
 netstat -lnt |grep -q ':7893 .*LISTEN'
}
valid_dir(){
 echo "$1" |grep -Eq '^/root/mt-core-backups/v[0-9]+\.[0-9]+\.[0-9]+\.[a-zA-Z0-9]{6}$' &&
 [ ! -L "$1" ] && [ "$(readlink -f "$1")" = "$1" ]
}
active(){
 last=$(cat "$R/active")
 valid_dir "$last"
 test -f "$last/committed"
 test -s "$last/old"
 test ! -L "$last/old"
 (cd "$last";sha256sum -c backup.sha >/dev/null)
 test "$(cat "$last/previous")" != "$(cat "$last/target")"
 test "$(cat "$last/target")" = "$(hash "$C")"
 test "$(hash "$last/old")" = "$(cat "$last/previous")"
}
drop(){
 valid_dir "$1" || return 1
 [ "$1" != "$(cat "$R/active" 2>/dev/null || true)" ] || return 1
 (cd "$1" && rm -f old previous oldtag target config.path fixed.sha before expected backup.sha after check.log guard.log guard.pid newtag restore.sh committed rollback && { [ ! -d decision ] || rmdir decision; })
 rmdir "$1"
}
case "$1" in
info)
 active
 label=$(cat "$last/oldtag")
 if [ "$label" = v0.0.0 ];then label=local;fi
 echo "$label" |grep -Eq '^(local|v[0-9]+\.[0-9]+\.[0-9]+)$'
 ver=$(head -1 "$last/before")
 echo "$ver"|grep -Eq '^alpha-g[0-9a-f]{7,40}$'
 printf '%s %s %s %s %s\n' "$label" "$ver" "$(stat -c %s "$last/old")" "$(date -r "$last/committed" '+%Y-%m-%d %H:%M:%S')" "$(cat "$last/previous")"
 exit 0;;
update|restore)
 if [ ! -d "$T" ];then mkdir -m 700 "$T";fi
 test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
 exec 9>"$T/lock"
 flock -n 9 || exit 1
 if [ "$1" = restore ];then
  active
  test "$2" = "$(cat "$last/previous")" || test "$2" = "$last"
  state restoring
 else state checking;fi
 setsid "$D/run.sh" worker "$@" </dev/null >"$T/log" 2>&1 &
 exit 0;;
guard)
 cd "$2"
 backup=$PWD
 test "$backup" = "$R/${backup##*/}"
 if [ "$1" = guard ];then
  echo $$ >guard.pid
  for i in $(seq 1 120);do
   if [ -f committed ];then exit 0;fi
   if [ "$i" -ge 12 ] && ! pidof clash_meta >/dev/null;then break;fi
   sleep 1
  done
  test ! -f committed || exit 0
  mkdir decision || exit 0
 fi
 valid_dir "$backup"
 trap 'state manual' EXIT
 sha256sum -c backup.sha
 cmp -s old "$C" || test "$(hash "$C")" = "$(cat target)"
 put old "$C"
 put previous "$D/known"
 put oldtag "$D/installed"
 pid=$(pidof clash_meta || true)
 if [ -n "$pid" ] && ! cmp -s old "/proc/$pid/exe";then kill -TERM "$pid";fi
 sleep 9
 cmp old /proc/$(pidof clash_meta)/exe
 cfg=$(cat config.path)
 probe >rollback
 cmp before rollback
 state rolledback
 trap - EXIT
 cd "$T";drop "$backup"
 rm -f package binary response
 exit 0;;
worker) ;;
*) exit 1;;
esac
cd "$T"
backup=''
fail(){
 state failed
 rm -f package binary response
 if [ -n "$backup" ];then cd "$T";drop "$backup";fi
}
trap fail EXIT
download(){
 curl -q --proto '=https' --proto-redir '=https' --fail --silent --show-error --location --max-redirs 5 --connect-timeout 8 --max-time "$3" --max-filesize "$2" -o "$4" "$1"
}
test "$(uname -m)" = x86_64
test "$(readlink -f /etc/openclash/clash)" = "$C"
pid=$(pidof clash_meta)
cmp "$C" "/proc/$pid/exe"
current=$(hash "$C")
cv=$("$C" -v | awk 'NR==1 {print $3}')
echo "$cv" |grep -Eq '^alpha-g[0-9a-f]{7,40}$'
test "$current" = "$(cat "$D/known")"
test "$("$D/mode.sh" info | cut -d' ' -f1)" = on
exec 7>>/tmp/lock/openclash_core.lock;flock -n 7
last=''
if [ -e "$R/active" ];then
 last=$(cat "$R/active")
 valid_dir "$last"
fi
if [ "$2" = restore ];then
 active
 ch=$(cat "$last/previous")
 test "$3" = "$ch" || test "$3" = "$last"
 ver=$(head -1 "$last/before")
 tag=$(cat "$last/oldtag")
 echo "$tag"|grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'
 cp "$last/old" binary
else
 test "$2" = update
missing(){ state missing;trap - EXIT;exit 0; }
lan=0
if sh "$D/choose.sh" router "${3:-online}";then
 read -r tag _ <router.plan
 lan=1
else
 rc=$?;if [ "$rc" = 12 ];then state older;trap - EXIT;exit 0;fi;test "$rc" -eq 10
if download "https://api.github.com/repos/$repo/releases/latest" 1048576 20 release && tag=$(lua "$D/read.lua" tag release);then
 [ "$tag" != missing ] || missing
else
 resolved=$(curl -q -fsSL --proto '=https' --proto-redir '=https' --max-redirs 4 --connect-timeout 6 --max-time 18 -w '%{url_effective}' -o /dev/null "https://github.com/$repo/releases/latest")
 tag=${resolved##*/}
 test "$resolved" = "https://github.com/$repo/releases/tag/$tag"
 echo "$tag"|grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'
 test "${#tag}" -lt 40
 printf '{"fallback":true,"tag_name":"%s"}' "$tag" >release
fi
status=$(curl -q -sS --proto '=https' --connect-timeout 8 --max-time 15 --max-filesize 16384 -w '%{http_code}' -o router "https://raw.githubusercontent.com/$repo/$tag/docs/releases/$tag/router.json")
[ "$status" != 404 ] || missing
test "$status" = 200
test "$(printf '%s\n%s\n' "$(cat "$D/installed")" "$tag"|sort -V|tail -1)" = "$tag" || { state older;trap - EXIT;exit 0; }
lua "$D/read.lua" plan router >fields
fi
read -r ver ah ch size bytes < fields
 if [ "$ch" = "$current" ];then rm -f router.asset;state same;trap - EXIT;exit 0;fi
 state installing
test "$(df -k /overlay |awk 'END{print $4}')" -gt 400000
test "$(df -k /tmp |awk 'END{print $4}')" -gt 300000
if [ "$lan" = 1 ];then mv router.asset package;else download "https://github.com/$repo/releases/download/$tag/$name" "$size" 180 package;fi
test "$(wc -c <package)" -eq "$size";test "$(hash package)" = "$ah"
test "$(tar -tzf package)" = clash
tar -tvzf package |grep -q '^-'
(ulimit -f 150000;tar -xOzf package clash >binary)
test "$(wc -c <binary)" -eq "$bytes"
fi
test "$(hash binary)" = "$ch"
test "$(df -k /overlay |awk 'END{print $4}')" -gt 320000
lua "$D/read.lua" elf binary
chmod 755 binary
test "$(./binary -v|awk 'NR==1{print $3}')" = "$ver"
cfg=$(tr '\000' '\n' <"/proc/$pid/cmdline"|awk 'p{print;exit} $0=="-f"{p=1}')
test "$(dirname "$cfg")" = /etc/openclash
test -f "$cfg"
ruby -ryaml -e 'x=YAML.load_file(ARGV[0],aliases:true);exit 1 unless (x["proxy-providers"]||{}).empty?' "$cfg"
ubus call service list '{"name":"openclash"}' |jsonfilter -e '@.openclash.instances.openclash.respawn.timeout' |grep -qx 5
mkdir -p "$R"
backup=$(mktemp -d "$R/$tag.XXXXXX")
cd "$backup"
cp -p "$C" old;cp -p "$D/known" previous;cp -p "$D/installed" oldtag
echo "$tag" >newtag
echo "$ch" >target
printf '%s\n' "$cfg" >config.path
sha256sum "$cfg" /etc/config/openclash /usr/share/openclash/openclash.sh /etc/config/network >fixed.sha
probe >before
test "$(head -1 before)" = "$cv"
sed "1s/.*/$ver/" before >expected
sha256sum old previous oldtag target config.path fixed.sha before expected >backup.sha
printf '#!/bin/sh\nexec %s/run.sh restore "%s"\n' "$D" "$backup" >restore.sh
SAFE_PATHS=/usr/share/openclash:/etc/ssl "$T/binary" -t -d /etc/openclash -f "$cfg" >check.log 2>&1
sha256sum -c backup.sha;sha256sum -c fixed.sha
test "$(hash old)" = "$current";cmp old "$C";cmp old "/proc/$pid/exe"
setsid "$D/run.sh" guard "$backup" </dev/null >guard.log 2>&1 &
sleep 1
kill -0 "$(cat guard.pid)"
trap - EXIT
state switching
put "$T/binary" "$C"
kill -TERM "$pid"
sleep 9
np=$(pidof clash_meta)
for i in 1 2;do
 test "$(pidof clash_meta)" = "$np"
 cmp "$C" "/proc/$np/exe"
 test "$(hash "$C")" = "$ch"
 sha256sum -c fixed.sha
 probe >after
 cmp expected after
 sleep 2
done
kill -0 "$(cat guard.pid)"
# Keep a verified copy for reapplication after an official overwrite.
pair=/etc/mt-openclash/pair
test -d "$pair"
put "$C" "$pair/$ch"
test "$(hash "$pair/$ch")" = "$ch"
put target "$D/known"
put newtag "$D/installed"
mkdir decision
touch committed
printf '%s\n' "$backup" >"$R/.active.$$"
mv "$R/.active.$$" "$R/active"
cd "$T"
rm -f binary package response
if [ -n "$last" ];then drop "$last" || { state cleanup;exit 1; };fi
if [ "$2" = restore ];then state restored;else state done;fi
