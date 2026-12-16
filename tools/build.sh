#!/usr/bin/env bash
set -euo pipefail
# Called from a face directory by its local wrapper.
device=$1
name=$2
shift 2

ciq="${CIQ_HOME:-$HOME/Library/Application Support/Garmin/ConnectIQ}"
sdk="${CIQ_SDK:-}"
if [[ -z "$sdk" && -f "$ciq/current-sdk.cfg" ]]; then
    sdk=$(tr -d '\r\n' < "$ciq/current-sdk.cfg")
fi
if [[ -n "$sdk" ]]; then
    export PATH="$sdk/bin:$PATH"
fi
key="${CIQ_KEY:-$ciq/developer_key.der}"
if ! command -v monkeyc >/dev/null; then
    echo 'Cannot find monkeyc. Set CIQ_SDK to the SDK folder that contains bin/.' >&2
    exit 1
fi
if [[ ! -f "$key" ]]; then
    echo 'Signing key missing. Set CIQ_KEY to the full path of your private .der file.' >&2
    exit 1
fi

mkdir -p bin
mode="${1:-release}"
flags=(-d "$device" -y "$key" -l 3 -w)
case "$mode" in
    release) flags+=(-f monkey.jungle -r -O 2) ;;
    sim) flags+=(-f monkey.jungle) ;;
    test) flags+=(-f 'monkey.jungle;test.jungle' -t) ;;
    *) echo 'Usage: ./build.sh [release|sim|test]' >&2; exit 2 ;;
esac
prg="bin/${name}-$mode.prg"
monkeyc "${flags[@]}" -o "$prg"
if [[ "$mode" == release ]]; then
    echo "Device build: $prg"
else
    args=("$prg" "$device")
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
