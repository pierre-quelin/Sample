#!/bin/sh
set -e

ROOT_DIR="$(cd "${0%/*}/.." && pwd)"
"${0%/*}/Build_Gen.sh"

PRESET="${CMAKE_PRESET:-linux-gcc-release}"
BIN_DIR="$ROOT_DIR/build/$PRESET"

if [ ! -f "$BIN_DIR/CTestTestfile.cmake" ] ; then
   echo "[INFO] No unit tests configured for Sample — skipping ctest."
   exit 0
fi

ctest --preset "$PRESET" --output-on-failure
