#!/usr/bin/env bash
# Build the Fluffy Mod Manager archive dist/AugmentOverhaul-<version>.zip from src/.
# The archive root mirrors the game folder: modinfo.ini plus reframework/autorun/...
set -euo pipefail

root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
version=$(sed -n 's/^version=//p' "$root/src/modinfo.ini" | tr -d '\r')
if [ -z "$version" ]; then
    echo "no version= line in src/modinfo.ini" >&2
    exit 1
fi

out="$root/dist/AugmentOverhaul-$version.zip"
mkdir -p "$root/dist"
rm -f "$out"
if command -v zip >/dev/null; then
    (cd "$root/src" && zip -q -r -X "$out" . -x '*.swp')
else
    (cd "$root/src" && python3 -m zipfile -c "$out" .)
fi
if command -v unzip >/dev/null; then
    unzip -l "$out"
else
    python3 -m zipfile -l "$out" 2>/dev/null || true
fi
echo "built $out"
