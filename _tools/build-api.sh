#!/bin/sh
# Writes the API documentation of the standard library into api/ (zevdoc, from the comments of the sources).
#   sh _tools/build-api.sh /path/to/zevic [ref]
# `ref` is the tag or branch the source links point to (default: v<VERSION>; `main` for the development version).
# Needs the zevdoc of that checkout (build/zevdoc) or one on PATH.
set -eu
ZEVIC="${1:?usage: build-api.sh <zevic checkout> [ref]}"
VERSION="$(cat "$ZEVIC/VERSION")"
REF="${2:-v$VERSION}"
case "$REF" in
    main) TITLE="Zevic standard library (development version)" ;;
    *) TITLE="Zevic standard library ${REF#v}" ;;
esac
ZEVDOC="$ZEVIC/build/zevdoc"
[ -x "$ZEVDOC" ] || ZEVDOC="$(command -v zevdoc)"
OUT="$(cd "$(dirname "$0")/.." && pwd)/api"
rm -rf "$OUT"
# the modules are stdlib/Zevic/<Name>/<Name>.zev; the links are made from the paths below stdlib/
(cd "$ZEVIC/stdlib" && "$ZEVDOC" Zevic -o "$OUT" --format html \
    --title "$TITLE" \
    --source-url "https://github.com/zevic-lang/zevic/blob/$REF/stdlib")
