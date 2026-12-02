#!/bin/sh
# Writes the API documentation of the standard library into api/ (zevdoc, from the comments of the sources).
#   sh _tools/build-api.sh /path/to/zevic [version]
# Needs the zevdoc of that checkout (build/zevdoc) or one on PATH.
set -eu
ZEVIC="${1:?usage: build-api.sh <zevic checkout> [version]}"
VERSION="${2:-$(cat "$ZEVIC/VERSION")}"
ZEVDOC="$ZEVIC/build/zevdoc"
[ -x "$ZEVDOC" ] || ZEVDOC="$(command -v zevdoc)"
OUT="$(cd "$(dirname "$0")/.." && pwd)/api"
rm -rf "$OUT"
(cd "$ZEVIC/packages/Zevic" && "$ZEVDOC" src -o "$OUT" --format html \
    --title "Zevic standard library $VERSION" \
    --source-url "https://github.com/zevic-lang/zevic/blob/v$VERSION/packages/Zevic/src")
