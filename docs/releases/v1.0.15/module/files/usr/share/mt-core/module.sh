#!/bin/sh
set -eu
umask 077
T=/tmp/mt-core
P=/etc/mt-openclash/packages
D=/usr/share/mt-core
pkg=luci-app-mt-openclash
repo=Jiang831/Mihomo-Tailscale-Core
test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
state(){ printf '{"code":"%s"}\n' "$1" >"$T/state.$$";mv "$T/state.$$" "$T/state"; }
verify(){
 test -f "$P/$1.ipk" && test -f "$P/$1.sha" &&
 test "$(sha256sum "$P/$1.ipk"|cut -d' ' -f1)" = "$(cat "$P/$1.sha")"
}
rollback(){
 verify previous || return 1
 version=$(cat "$P/previous.version") || return 1
 echo "$version" | grep -Eq '^2[.][0-9]+[.][0-9]+$' || return 1
 backup="$P/previous.ipk"
 if [ "$version" = 2.0.4 ];then
  version=2.0.3
  backup="$P/rollback203.ipk"
  test -f "$backup" && test ! -L "$backup" && test "$(sha256sum "$backup"|cut -d' ' -f1)" = ae5b733ea1040c1992698ebc25d16bf5c0278d5903f191f0df0cd80cbb510128 || return 1
 fi
}
case "$1" in
info)
 rollback && echo "$version" && stat -c %s "$backup" && date -r "$backup" '+%Y-%m-%d %H:%M:%S' && cat "$P/previous.version"
 exit;;
module|undo|repair)
 exec 9>"$T/lock";flock -n 9 || exit 1
 state maintenance
 setsid /bin/sh "$D/module.sh" worker "$1" </dev/null >"$T/module.log" 2>&1 &
 exit;;
worker) case "$2" in module|undo|repair) ;; *) exit 1;; esac;;
*) exit 1;;
esac
trap 'state modfail' EXIT
if [ "$2" = repair ];then
 flock -u 9
 "$D/repair.sh" manual
 state repaired;trap - EXIT;exit
fi
mkdir -p "$P"
cd "$P"
installed=$(cat "$D/version")
fetch(){ curl -q -fsSL --proto '=https' --proto-redir '=https' --max-redirs 5 --max-time 45 --max-filesize 2097152 "$1" -o "$2"; }
if [ "$2" = module ];then
 echo "$installed"|grep -Eq '^2[.][0-9]+[.][0-9]+$'
 verify current
 test "$(cat current.version)" = "$installed"
 test -s /etc/mt-openclash/pair/current
 if sh "$D/choose.sh" module "${3:-online}";then
  read -r tag version sha size <"$T/module.plan"
  if [ "$version" = "$installed" ];then test "$sha" = "$(cat current.sha)";rm -f "$T/module.asset";state modsame;trap - EXIT;exit;fi
  mv "$T/module.asset" "$T/next.ipk"
 else
 rc=$?;if [ "$rc" = 12 ];then state modolder;trap - EXIT;exit 0;fi;test "$rc" -eq 10
 url=$(curl -q -fsSL --proto '=https' --proto-redir '=https' --max-redirs 5 --max-time 25 -w '%{url_effective}' -o /dev/null "https://github.com/$repo/releases/latest")
 tag=${url##*/}
 test "$url" = "https://github.com/$repo/releases/tag/$tag"
 echo "$tag"|grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'
 fetch "https://raw.githubusercontent.com/$repo/$tag/docs/releases/$tag/module2.json" "$T/module2.json"
 version=$(jsonfilter -i "$T/module2.json" -e '@.version')
 sha=$(jsonfilter -i "$T/module2.json" -e '@.sha256')
 echo "$version"|grep -Eq '^2\.[0-9]+\.[0-9]+$'
 echo "$sha"|grep -Eq '^[0-9a-f]{64}$'
 test "$(jsonfilter -i "$T/module2.json" -e '@.name')" = "${pkg}_${version}_all.ipk"
 if [ "$version" = "$installed" ];then test "$sha" = "$(cat current.sha)";state modsame;trap - EXIT;exit;fi
 test "$(printf '%s\n%s\n' "$version" "$installed"|sort -V|tail -1)" = "$version" || { state modolder;trap - EXIT;exit; }
 fetch "https://github.com/$repo/releases/download/$tag/${pkg}_${version}_all.ipk" "$T/next.ipk"
 test "$(wc -c <"$T/next.ipk")" -eq "$(jsonfilter -i "$T/module2.json" -e '@.size')"
 test "$(sha256sum "$T/next.ipk"|cut -d' ' -f1)" = "$sha"
 fi
else
 test "$2" = undo
 if grep -q "project.rb reload" /etc/openclash/custom/openclash_custom_overwrite.sh;then exit 1;fi
 rollback
 echo "$version"|grep -Eq '^2[.][0-9]+[.][0-9]+$'
 cp "$backup" "$T/next.ipk"
 cmp "$backup" "$T/next.ipk"
fi
verify current
test "$(cat current.version)" = "$installed"
cp "$T/next.ipk" next.ipk
sha256sum next.ipk |cut -d' ' -f1 >next.sha
echo "$version" >next.version
if [ -d /etc/mt-openclash/providers ];then
 (cd /etc/mt-openclash/providers;sha256sum -c files.sha >/dev/null)
 saved=$(mktemp -d /etc/mt-openclash/pre-module.XXXXXX)
 cp -pR /etc/mt-openclash/providers "$saved/"
fi
opkg --force-downgrade install "$P/next.ipk" || { opkg --force-downgrade --force-reinstall install "$P/current.ipk";exit 1; }
if [ "$(cat "$D/version")" != "$version" ] || ! (cd "$D";sha256sum -c files.sha);then
 opkg --force-downgrade --force-reinstall install "$P/current.ipk";exit 1
fi
if [ -n "${saved:-}" ];then
 for f in adapter handler.sh files.sha;do cmp "$saved/providers/$f" "/etc/mt-openclash/providers/$f";done
fi
for ext in ipk version sha;do mv -f "current.$ext" "previous.$ext";mv -f "next.$ext" "current.$ext";done
flock -u 9
"$D/repair.sh" manual
state moddone;trap - EXIT
