#!/bin/sh
set -e

ROOT_DIR="$(cd "${0%/*}/.." && pwd)"
if [ -f "$ROOT_DIR/Description.xml" ] ; then
   # shellcheck source=ResolveDescription.sh
   . "$ROOT_DIR/tools/ResolveDescription.sh" || exit 1
   if command -v python3 >/dev/null 2>&1 ; then _PY=python3; else _PY=python; fi
   $_PY "$ROOT_DIR/tools/Dependencies.py" -d "$ROOT_DIR/Description.xml" clean || exit 1
fi

rm -rf "$ROOT_DIR/build" "$ROOT_DIR/build-cov" "$ROOT_DIR/build-check" "$ROOT_DIR/build-perf" "$ROOT_DIR/dist"
