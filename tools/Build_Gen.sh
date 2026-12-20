#!/bin/sh
set -e

ROOT_DIR="$(cd "${0%/*}/.." && pwd)"
cd "$ROOT_DIR"

if [ -f "$ROOT_DIR/Description.xml" ] ; then
   # shellcheck source=ResolveDescription.sh
   . "$ROOT_DIR/tools/ResolveDescription.sh" || exit 1
elif [ -z "$BUILD_TARGET" ] ; then
   export BUILD_TARGET=linux-x86_64-trixie
fi
export BUILD_TARGET

PRESET="${CMAKE_PRESET:-linux-gcc-release}"
case "$PRESET" in
   linux-gcc-coverage) BIN_DIR="$ROOT_DIR/build-cov" ;;
   linux-gcc-perf)     BIN_DIR="$ROOT_DIR/build-perf" ;;
   *)                  BIN_DIR="$ROOT_DIR/build/$PRESET" ;;
esac

mkdir -p "$ROOT_DIR/dist"
cmake --preset "$PRESET"
cmake --build --preset "$PRESET" --parallel "$(nproc)"
cmake --install "$BIN_DIR"
