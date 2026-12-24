#!/bin/sh
# Download and verify only. Installing upstream packages may restart services.
set -eu
umask 077
D=/usr/share/mt-core
T=/tmp/mt-core
cd "$T"
if sh "$D/choose.sh" plugin online;then
 read -r tag version sha size <plugin.plan
 source=LAN
else
 test "$?" -eq 10
 source=GitHub
 repo=vernesong/OpenClash
 curl -q -fsS --proto '=https' --max-time 20 --max-filesize 1048576 -o plugin.release "https://api.github.com/repos/$repo/releases/latest"
 lua "$D/read.lua" plugin plugin.release >plugin.plan
 read -r tag version sha size <plugin.plan
 curl -q -fsSL --proto '=https' --proto-redir '=https' --max-redirs 5 --max-time 120 --max-filesize "$size" -o plugin.asset "https://github.com/$repo/releases/download/$tag/luci-app-openclash_${version}_all.ipk"
fi
test "$(wc -c <plugin.asset)" -eq "$size"
test "$(sha256sum plugin.asset|cut -d' ' -f1)" = "$sha"
cur=$(sed -n 's/^Version: //p' /usr/lib/opkg/info/luci-app-openclash.control)
test -n "$cur"
opkg compare-versions "$version" '>=' "$cur"
mv plugin.asset plugin.ipk
printf '%s %s %s\n' "$version" "$source" "$sha" >plugin.verified

