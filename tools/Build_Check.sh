#!/bin/sh
set -e

ROOT_DIR="$(cd "${0%/*}/.." && pwd)"
cd "$ROOT_DIR"

if [ -f "$ROOT_DIR/Description.xml" ] ; then
   # shellcheck source=ResolveDescription.sh
   . "$ROOT_DIR/tools/ResolveDescription.sh" || exit 1
   if command -v python3 >/dev/null 2>&1 ; then _PY=python3; else _PY=python; fi
   $_PY "$ROOT_DIR/tools/Dependencies.py" -d "$ROOT_DIR/Description.xml" check || exit 1
fi

PRESET="${CMAKE_PRESET:-linux-gcc-release}"
BIN_DIR="$ROOT_DIR/build/$PRESET"
if [ ! -f "$BIN_DIR/CMakeCache.txt" ] ; then
   cmake --preset "$PRESET"
fi

mkdir -p "$ROOT_DIR/build-check/cppcheck" "$ROOT_DIR/dist"
cppcheck -j"$(nproc)" \
   --cppcheck-build-dir="$ROOT_DIR/build-check/cppcheck" \
   --project="$BIN_DIR/compile_commands.json" \
   -i"$ROOT_DIR/lib" --suppress="*:*lib/*" \
   -i"$ROOT_DIR/tests" --suppress="*:*tests/*" \
   --enable=all --suppress=missingIncludeSystem --inconclusive --inline-suppr \
   --xml --xml-version=2 2> "$ROOT_DIR/dist/cppcheck-result.xml"

if [ -f "$ROOT_DIR/tools/CppcheckSummary.py" ] ; then
   python3 "$ROOT_DIR/tools/CppcheckSummary.py" \
      --xml "$ROOT_DIR/dist/cppcheck-result.xml" \
      --root "$ROOT_DIR" \
      --artifact-name "sample-${BUILD_TARGET:-$PRESET}-cppcheck"
fi
