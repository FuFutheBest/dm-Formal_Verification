#!/bin/sh
# compile.sh: build the example's C program in each mode of config.sh inside
# the pinned TOOLCHAIN container, print disassembly, and verify SHA256SUMS.
#
#   scripts/compile.sh <example-dir> [--update-sums]
set -eu

if [ $# -lt 1 ]; then
  echo "usage: $0 <example-dir> [--update-sums]" >&2
  exit 2
fi
HERE=$(cd "$1" && pwd)
shift
UPDATE_SUMS=0
if [ "${1:-}" = "--update-sums" ]; then
  UPDATE_SUMS=1
fi

. "$HERE/config.sh"
cd "$HERE"

CMDS=""
for m in $MODES; do
  eval "f=\$FLAGS_$m"
  echo "== $BIN.$m: clang $CFLAGS $f $SRC -o $BIN.$m"
  CMDS="$CMDS clang $CFLAGS $f $SRC -o $BIN.$m && llvm-objdump -d $BIN.$m > $BIN.$m.s &&"
done
LAST=$(echo "$MODES" | awk '{print $NF}')
echo "== machine code of $BIN.$LAST"
docker run --rm --platform "$DOCKER_PLATFORM" -u "$(id -u):$(id -g)" \
  -v "$HERE":/w -w /w --entrypoint sh "$TOOLCHAIN" -c "
  $CMDS llvm-objdump -d --no-show-raw-insn $BIN.$LAST | sed -n '/^Disassembly/,\$p'"

if [ "$UPDATE_SUMS" -eq 1 ]; then
  echo "== updating SHA256SUMS and .s disassemblies"
  : > SHA256SUMS
  if [ -n "${BUGFIX_HEADER:-}" ]; then
    SUM_TARGETS="$SRC"
  else
    SUM_TARGETS=""
    for m in $MODES; do SUM_TARGETS="$SUM_TARGETS $BIN.$m"; done
  fi
  for t in $SUM_TARGETS; do
    if command -v sha256sum >/dev/null 2>&1; then
      sha256sum "$t" >> SHA256SUMS
    else
      shasum -a 256 "$t" >> SHA256SUMS
    fi
  done
  cat SHA256SUMS
  exit 0
fi

if [ -n "${BUGFIX_HEADER:-}" ]; then
  echo "== checking $SRC against SHA256SUMS"
  if sha256_check SHA256SUMS; then
    echo "OK: $SRC matches SHA256SUMS and binaries were compiled from $SRC + $BUGFIX_HEADER."
  else
    echo "MISMATCH: $SRC differs from SHA256SUMS (only edit $BUGFIX_HEADER and proof/Proof.v)." >&2
    exit 1
  fi
else
  echo "== checking the binaries against SHA256SUMS"
  if sha256_check SHA256SUMS; then
    echo "OK: these are the binaries the proofs are about."
  else
    echo "MISMATCH: these binaries differ from the proved ones; the proofs in proof/ may no longer hold." >&2
    exit 1
  fi
fi
