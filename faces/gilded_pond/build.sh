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
flags=(-d fr265 -y "$key" -l 2 -w)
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
    connectiq
    if [[ "$mode" == test ]]; then
        monkeydo "$prg" fr265 -t
    else
        monkeydo "$prg" fr265
    fi
fi
