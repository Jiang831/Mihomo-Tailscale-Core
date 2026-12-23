#!/bin/sh
set -eu
umask 077
D=/usr/share/mt-core
M=/etc/mt-openclash
T=/tmp/mt-core
mkdir -p "$T" "$M"
test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
exec 9>"$T/lock";flock -n 9 || exit 0
if pgrep -x opkg >/dev/null;then exit 0;fi
sub=/usr/share/openclash/openclash.sh
page=/usr/lib/lua/luci/view/openclash/update.htm
status=/usr/lib/lua/luci/view/openclash/status.htm
js=/www/luci-static/resources/openclash/js/status.js
result(){ echo "$1" >"$T/health.new";mv "$T/health.new" "$T/health"; }
trap 'result incompatible' EXIT
private=none
if [ -d "$M/providers" ];then
 (cd "$M/providers";sha256sum -c files.sha >/dev/null;bash -n handler.sh)
 private=private
fi
before=$(sha256sum "$sub" "$page" "$status" "$js")
if [ "$1" = auto ] && [ -f "$T/hooks" ] && [ "$(cat "$T/hooks")" = "$before $private" ];then
 result ok;trap - EXIT;exit 0
fi
tmp=$(mktemp -d "$T/patch.XXXXXX")
trap 'rm -rf "$tmp";result incompatible' EXIT
for n in page status js sub;do
 case "$n" in page) f=$page;;status) f=$status;;js) f=$js;;sub) f=$sub;;esac
 test -f "$f";test ! -L "$f";cp -p "$f" "$tmp/$n"
done
lua "$D/adapt.lua" "$tmp" "$private"
if [ "$private" = private ];then
 test "$(sha256sum "$tmp/context"|cut -d' ' -f1)" = ec53ca5785b55ca2e3a691b92202047fa45162a945be15c46653c10247398163
fi
bash -n "$tmp/sub.new"
test "$before" = "$(sha256sum "$sub" "$page" "$status" "$js")"
if [ "$1" = probe ];then rm -rf "$tmp";trap - EXIT;exit 0;fi
pgrep -x opkg >/dev/null && exit 1
put(){
 f=$2
 if cmp -s "$tmp/$1.new" "$f";then return 0;fi
 cmp "$tmp/$1" "$f"
 mkdir -p "$M/original"
 cp -p "$f" "$M/original/$1"
 t=$(mktemp "$f.XXXXXX")
 cp -p "$f" "$t";cat "$tmp/$1.new" >"$t";cmp "$tmp/$1.new" "$t";mv "$t" "$f"
}
put sub "$sub";put js "$js";put status "$status";put page "$page"
sha256sum "$sub" "$page" "$status" "$js" > "$M/managed.sha"
echo "$(sha256sum "$sub" "$page" "$status" "$js") $private" > "$T/hooks"
rm -rf "$tmp";result ok;trap - EXIT
