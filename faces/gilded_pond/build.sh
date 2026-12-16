#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

ciq="${CIQ_HOME:-$HOME/Library/Application Support/Garmin/ConnectIQ}"
sdk="${CIQ_SDK:-}"
if [[ -z "$sdk" && -f "$ciq/current-sdk.cfg" ]]; then
    sdk=$(cat "$ciq/current-sdk.cfg")
fi
if [[ -n "$sdk" ]]; then
    export PATH="$sdk/bin:$PATH"
fi
key="${CIQ_KEY:-$ciq/developer_key.der}"
if ! command -v monkeyc >/dev/null || [[ ! -f "$key" ]]; then
    echo 'Install the Connect IQ SDK and set CIQ_KEY to a developer .der file. See README.md.' >&2
    exit 1
fi

mkdir -p bin
mode="${1:-release}"
flags=(-d fr265 -y "$key" -l 3 -w)
case "$mode" in
    release) flags+=(-f monkey.jungle -r -O 2) ;;
    sim) flags+=(-f monkey.jungle) ;;
    test) flags+=(-f 'monkey.jungle;test.jungle' -t) ;;
    *) echo 'Usage: ./build.sh [release|sim|test]' >&2; exit 2 ;;
esac
prg="bin/GildedPond-$mode.prg"
monkeyc "${flags[@]}" -o "$prg"
if [[ "$mode" == release ]]; then
    echo "Device build: $prg"
else
    args=("$prg" fr265)
    if [[ "$mode" == test ]]; then args+=(-t); fi
    # On a cold launch the simulator window may open before it accepts builds.
    log="bin/$mode.log"
    for attempt in 1 2; do
        connectiq
        status=0
        monkeydo "${args[@]}" 2>&1 | tee "$log" || status=$?
        if ! grep -q 'Unable to connect to simulator' "$log"; then break; fi
        if [[ "$attempt" == 2 ]]; then exit 1; fi
    done
    if [[ "$mode" == test ]]; then
        # Some Mac SDKs return 1 on success. Require the test runner's verdict.
        grep -Eq '^PASSED \(passed=[1-9][0-9]*, failed=0, errors=0\)' "$log"
    else
        exit "$status"
    fi
fi
