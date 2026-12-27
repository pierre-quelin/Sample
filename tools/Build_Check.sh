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
REPORT_DIR="$ROOT_DIR/build-check"
if [ ! -f "$BIN_DIR/CMakeCache.txt" ] ; then
   cmake --preset "$PRESET"
fi

mkdir -p "$REPORT_DIR/cppcheck" "$ROOT_DIR/dist"
cppcheck -j"$(nproc)" \
   --cppcheck-build-dir="$REPORT_DIR/cppcheck" \
   --project="$BIN_DIR/compile_commands.json" \
   --library=boost \
   --library="$ROOT_DIR/tools/cppcheck-thirdparty.cfg" \
   -i"$ROOT_DIR/lib" --suppress="*:*lib/*" \
   -i"$ROOT_DIR/tests" --suppress="*:*tests/*" \
   --enable=all --suppress=missingIncludeSystem --inconclusive --inline-suppr \
   --checkers-report="$REPORT_DIR/checkers-report.txt" \
   --xml --xml-version=2 2> "$ROOT_DIR/dist/cppcheck-result.xml"

if command -v cppcheck-htmlreport >/dev/null 2>&1 ; then
   cppcheck-htmlreport \
      --title="Sample" \
      --file="$ROOT_DIR/dist/cppcheck-result.xml" \
      --checkers-report-file="$REPORT_DIR/checkers-report.txt" \
      --report-dir="$REPORT_DIR" \
      --source-dir="$ROOT_DIR"
fi

if [ -f "$ROOT_DIR/tools/CppcheckSummary.py" ] ; then
   python3 "$ROOT_DIR/tools/CppcheckSummary.py" \
      --xml "$ROOT_DIR/dist/cppcheck-result.xml" \
      --root "$ROOT_DIR" \
      --artifact-name "sample-${BUILD_TARGET:-$PRESET}-cppcheck"
fi

_RUN_CLANG_TIDY=$(command -v run-clang-tidy || ls /usr/bin/run-clang-tidy-[0-9]* 2>/dev/null | sort -V | tail -n1 || true)
if [ -n "$_RUN_CLANG_TIDY" ] ; then
   "$_RUN_CLANG_TIDY" -p "$BIN_DIR" -j"$(nproc)" -quiet "^$ROOT_DIR/src/" > "$REPORT_DIR/clang-tidy.txt" 2>&1
   cat "$REPORT_DIR/clang-tidy.txt"
fi
