#!/bin/sh
# Builds and runs Galva's tests: every tests/*.zn, or the ones named.
#   tests/run.sh            all of them
#   tests/run.sh model fx   only these
# JOBS says how many run at once (2). Everything lands in a scratch folder.
set -u
here=$(cd "$(dirname "$0")" && pwd)
zinc=${ZINC:-zinc}
out=${OUT:-$(mktemp -d)}
export HOME="$out/home" XDG_CACHE_HOME="$out/cache"
mkdir -p "$HOME" "$XDG_CACHE_HOME"
cp "$here"/lottie/p* "$HOME"
unset XDG_CONFIG_HOME
if [ $# -eq 0 ]; then
    set -- $(cd "$here" && ls *.zn | sed 's/\.zn$//' | grep -v -e gallery -e _host -e make_)
fi
one() {
    if "$zinc" "$here/$1.zn" -O2 -o "$out/$1" >"$out/$1.log" 2>&1 &&
        (cd "$here" && timeout 180 "$out/$1") >>"$out/$1.log" 2>&1; then
        echo "ok    $1"
    else
        echo "FAIL  $1"
        tail -20 "$out/$1.log" | sed 's/^/      /'
        : >"$out/failed"
    fi
}
rm -f "$out/failed"
running=0
for name in "$@"; do
    one "$name" &
    running=$((running + 1))
    if [ "$running" -ge "${JOBS:-2}" ]; then
        wait
        running=0
    fi
done
wait
[ ! -e "$out/failed" ]
