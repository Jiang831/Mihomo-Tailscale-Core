#!/bin/sh
set -eu
umask 077
M=/etc/mt-openclash
D=/usr/share/mt-core
T=/tmp/mt-core
I=$T/inbox
test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
exec 9>"$T/lock"
flock -n 9
cd "$I"
put(){
 cp "$1" "$2.new"
 cmp "$1" "$2.new"
 mv "$2.new" "$2"
}
keyhash(){
 openssl pkey -pubin -in "$1" -outform DER -out key.der 2>/dev/null
 sha256sum key.der | cut -d' ' -f1
}
case "$1" in
 save|reset)
 if [ "$1" = reset ];then
  if [ -s "$M/source.default" ];then cp "$M/source.default" url;else : >url;fi
  echo auto >mode
 fi
 grep -Eq '^(auto|github|local)$' mode
 if [ -s url ];then
  grep -Eq '^https?://[A-Za-z0-9.-]+(:[0-9]+)?/([A-Za-z0-9_.-]+/)*updates/openclash2/$' url
  if [ ! -s "$M/source.default" ];then
   if [ -s "$M/source.url" ];then put "$M/source.url" "$M/source.default";else put url "$M/source.default";fi
  fi
  put url "$M/source.url"
 fi
 put mode "$M/source.mode"
 ;;
 inspect|trust)
 grep -q '^-----BEGIN PUBLIC KEY-----' pem
 openssl rsa -pubin -in pem -pubout -out clean.pem 2>/dev/null
 openssl rsa -pubin -in clean.pem -text -noout 2>/dev/null | grep -Eq '(2048|3072|4096) bit'
 fp=$(keyhash clean.pem)
 if [ "$1" = inspect ];then echo "$fp" >fingerprint;exit;fi
 test "$(cat confirm)" = "$fp"
 if [ -s "$M/publisher.pub" ];then put "$M/publisher.pub" "$M/publisher.previous";fi
 put clean.pem "$M/publisher.pub"
 ;;
 test)
 if sh "$D/local.sh" "$2" probe;then
  echo "$2 local $(date +%s)" >"$T/source.last"
 else
  echo "$2 unavailable $(date +%s)" >"$T/source.last";exit 1
 fi
 ;;
 check|apply)
 case "$2" in module|plugin|router) ;; *) exit 1;;esac
 sh "$D/local.sh" "$2" verify
 if [ "$1" = check ];then sha256sum index sig asset kind >checked;exit;fi
 test -s checked
 sha256sum -c checked >/dev/null
 test "$(df -k /tmp | awk 'END{print $4}')" -gt "$((65536 + $(wc -c <asset) / 300))"
 rm -f checked
 # Copy an immutable snapshot under the worker lock. No user file names.
 mkdir -p "$T/offline"
 for f in index sig asset;do put "$f" "$T/offline/$f";done
 printf '{"code":"maintenance"}\n' >"$T/state.new";mv "$T/state.new" "$T/state"
 case "$2" in
 router) set -- "$D/run.sh" worker update offline;;
 module) set -- "$D/module.sh" worker module offline;;
 plugin) set -- "$D/module.sh" worker installplugin offline;;
 esac
 cd "$T"
 setsid /bin/sh "$@" </dev/null >"$T/offline.log" 2>&1 &
 ;;
 *) exit 1;;
esac
