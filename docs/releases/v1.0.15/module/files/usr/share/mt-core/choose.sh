#!/bin/sh
set -eu
umask 077
M=/etc/mt-openclash
T=/tmp/mt-core
D=/usr/share/mt-core
kind=$1
policy=$(cat "$M/source.mode" 2>/dev/null || echo auto)
record(){
 printf '%s %s %s\n' "$kind" "$1" "$(date +%s)" >"$T/source.last.new"
 mv "$T/source.last.new" "$T/source.last"
}
if [ "$2" = offline ];then
 record offline
 sh "$D/local.sh" "$kind" offline
 exit 0
fi
case "$policy" in
 github) record github;exit 10;;
 local|auto)
 if sh "$D/local.sh" "$kind";then record local;exit 0;else rc=$?;fi
 if [ "$rc" = 12 ];then record local;exit 12;fi
 if [ "$policy" = auto ];then record fallback;exit 10;fi
 record unavailable;exit 1;;
 *) exit 1;;
esac
