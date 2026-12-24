#!/bin/sh
set -eu
umask 077
D=/usr/share/mt-core
M=/etc/mt-openclash
T=/tmp/mt-core
cd "$T"
sh "$D/choose.sh" plugin offline
read -r tag version sha size <plugin.plan
current=$(sed -n 's/^Version: //p' /usr/lib/opkg/info/luci-app-openclash.control)
test -n "$current"
if [ "$version" = "$current" ];then echo same;exit 0;fi
opkg compare-versions "$version" '>' "$current"
test "$(sha256sum plugin.asset|cut -d' ' -f1)" = "$sha"
mv plugin.asset offline/plugin.ipk
if [ -d "$M/providers" ];then
 (cd "$M/providers";sha256sum -c files.sha >/dev/null)
fi
B=$(mktemp -d "$M/before-plugin.XXXXXX")
if [ -d "$M/providers" ];then cp -pR "$M/providers" "$B/";fi
cp -p /etc/config/openclash "$B/openclash"
cp -p /usr/share/openclash/openclash.sh "$B/openclash.sh"
echo "$current" >"$B/version"
opkg --noaction install "$T/offline/plugin.ipk" >&2
opkg install "$T/offline/plugin.ipk" >&2
test "$(sed -n 's/^Version: //p' /usr/lib/opkg/info/luci-app-openclash.control)" = "$version"
if [ -d "$B/providers" ];then
 for f in handler.sh adapter files.sha;do cmp "$B/providers/$f" "$M/providers/$f";done
fi
echo installed
