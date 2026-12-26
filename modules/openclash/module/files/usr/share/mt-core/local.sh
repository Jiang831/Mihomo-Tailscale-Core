#!/bin/sh
# Run as a separate process. Only verified files leave the staging directory.
set -eu
umask 077
M=/etc/mt-openclash
D=/usr/share/mt-core
T=/tmp/mt-core
kind=$1
case "$kind" in router|module|plugin) ;; *) exit 1;; esac
how=${2:-online}
case "$how" in
 offline) input=$T/offline;;
 verify) input=$T/inbox;;
 online|probe)
base=$(cat "$M/source.url")
echo "$base" | grep -Eq '^https?://[A-Za-z0-9.-]+(:[0-9]+)?/([A-Za-z0-9_.-]+/)*updates/openclash2/$'
test "$(printf %s "$base" | wc -l)" -eq 0
 ;;
 *) exit 1;;
esac
dir=$(mktemp -d "$T/local.XXXXXX")
cd "$dir"
trap 'rm -f index sig asset meta plan fields release router; rmdir "$dir"' EXIT
fetch(){
 if [ "$how" = offline ] || [ "$how" = verify ];then
  test "$(wc -c <"$input/$4")" -le "$2"
  cp "$input/$4" "$4"
  return
 fi
 curl -q --noproxy '*' --proto '=http,https' -fsS --connect-timeout 3 --max-time "$3" --max-filesize "$2" -o "$4" "$base$1"
}
hash(){ sha256sum "$1" | cut -d' ' -f1; }
fetch latest.json 16384 6 index
fetch "$(hash index).sig" 512 5 sig
openssl dgst -sha256 -verify "$M/publisher.pub" -signature sig index >/dev/null
get(){ jsonfilter -i index -e "@.$1"; }
test "$(get schema)" = 1
stamp=$(get published)
now=$(date +%s)
test "$stamp" -ge "$((now-2592000))"
test "$stamp" -le "$((now+300))"
if [ -f "$M/latest.time" ];then test "$stamp" -ge "$(cat "$M/latest.time")";fi
tag=$(get tag)
echo "$tag"|grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'
newer(){ test "$(printf '%s\n%s\n' "$1" "$2"|sort -V|tail -1)" = "$2"; }
name=$(get "$kind.name")
size=$(get "$kind.size")
sha=$(get "$kind.sha256")
version=$(get "$kind.version")
echo "$sha"|grep -Eq '^[0-9a-f]{64}$'
test "$size" -gt 0
case "$kind" in
 router)
  newer "$(cat "$D/installed")" "$tag"
  test "$name" = clash-linux-amd64-v1.tar.gz
  test "$size" -lt 67108864
  get router >meta
  ;;
 module)
  echo "$version"|grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'
  test "$name" = "luci-app-mt-openclash_${version}_all.ipk"
  newer "$(cat "$D/version")" "$version"
  test "$size" -le 2097152
  ;;
 plugin)
  echo "$version"|grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-r?[0-9]+)?$'
  test "$name" = "luci-app-openclash_${version}_all.ipk"
  test "$size" -lt 33554432
  if [ -s /usr/lib/opkg/info/luci-app-openclash.control ];then
   cur=$(sed -n 's/^Version: //p' /usr/lib/opkg/info/luci-app-openclash.control)
   opkg compare-versions "$version" '>=' "$cur"
  fi
  ;;
esac
fetch "$sha/$name" "$size" 120 asset
test "$(wc -c <asset)" -eq "$size"
test "$(hash asset)" = "$sha"
printf '%s %s %s %s\n' "$tag" "$version" "$sha" "$size" >plan
if [ "$kind" = router ];then
 printf '{"fallback":true,"tag_name":"%s"}' "$tag" >release
 cp meta router
 lua "$D/read.lua" plan router >fields
 rm -f release router
 if [ "$how" = online ] || [ "$how" = offline ];then
 mv fields "$T/fields"
 mv meta "$T/router"
 fi
fi
if [ "$how" = verify ] || [ "$how" = probe ];then
 mv plan "$T/inbox/plan"
 exit 0
fi
echo "$stamp" >"$M/latest.time.new"
mv "$M/latest.time.new" "$M/latest.time"
mv asset "$T/$kind.asset"
mv plan "$T/$kind.plan"

