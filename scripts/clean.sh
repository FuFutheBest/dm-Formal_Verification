#!/bin/sh
# clean.sh: remove build artifacts (and optionally proof / binaries).
#
#   scripts/clean.sh <example-dir>              remove _build/, generated/, caches, empty mount points
#   scripts/clean.sh <example-dir> --proof      also remove PROOF_FILES in proof/
#   scripts/clean.sh <example-dir> --all        also remove PROOF_FILES and binaries
set -eu

if [ $# -lt 1 ]; then
  echo "usage: $0 <example-dir> [--proof|--all]" >&2
  exit 2
fi
HERE=$(cd "$1" && pwd)
cd "${HERE:?}"

MODE="${2:-build}"
case "$MODE" in
  build|"") RM_PROOF=0; RM_BIN=0 ;;
  --proof)  RM_PROOF=1; RM_BIN=0 ;;
  --all)    RM_PROOF=1; RM_BIN=1 ;;
  *) echo "usage: $0 <example-dir> [--proof|--all]" >&2; exit 2 ;;
esac

if [ "$RM_PROOF" -eq 1 ]; then
  eval "$(grep '^PROOF_FILES=' config.sh)"
  for f in $PROOF_FILES; do
    case "$f" in */*|.*|"") continue ;; esac
    case "$f" in Statements.v|Images.v|Lab3Support.v) continue ;; esac
    if [ -f "./proof/$f" ]; then echo "removing $HERE/proof/$f"; rm -f "./proof/$f"; fi
  done
fi

if [ -d generated ]; then echo "removing $HERE/generated"; rm -rf ./generated; fi
if [ -d _build ]; then echo "removing $HERE/_build"; rm -rf ./_build; fi
for f in .lia.cache .nia.cache; do
  if [ -f "./$f" ]; then echo "removing $HERE/$f"; rm -f "./$f"; fi
done
if [ -d theories ]; then
  if rmdir theories 2>/dev/null; then
    echo "removing $HERE/theories (empty mount point)"
  else
    echo "keeping $HERE/theories: it is not empty" >&2
  fi
fi
if [ -d support ]; then
  if rmdir support 2>/dev/null; then
    echo "removing $HERE/support (empty mount point)"
  else
    echo "keeping $HERE/support: it is not empty" >&2
  fi
fi

if [ "$RM_BIN" -eq 1 ]; then
  eval "$(grep -E '^(BIN|MODES)=' config.sh)"
  for m in $MODES; do
    if [ -f "./$BIN.$m" ]; then echo "removing $HERE/$BIN.$m"; rm -f "./$BIN.$m"; fi
  done
fi
echo "clean complete in $HERE."
