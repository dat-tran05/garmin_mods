#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec ../../tools/build.sh fr265 GildedPond "$@"
