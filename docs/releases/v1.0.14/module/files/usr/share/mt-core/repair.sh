#!/bin/sh
set -eu
umask 077
D=/usr/share/mt-core
T=/tmp/mt-core
M=/etc/mt-openclash
test ! -L "$T";test "$(stat -c %u:%a "$T")" = 0:700
exec 9>"$T/lock";flock -n 9 || exit 0
health=incompatible
if (cd "$D" && sha256sum -c files.sha >/dev/null) && (cd "$M/providers" && sha256sum -c files.sha >/dev/null && bash -n handler.sh);then
 case "$("$D/mode.sh" info | cut -d' ' -f1)" in on|off) health=ok;;esac
fi
echo "$health" >"$T/health.new";mv "$T/health.new" "$T/health"
