#!/bin/sh
# top.sh: open an interactive `rocq top` session on a compiled example proof.
#
#   scripts/top.sh <example-dir> [target-dir]
set -eu

if [ $# -lt 1 ]; then
  echo "usage: $0 <example-dir> [target-dir]" >&2
  exit 2
fi
HERE=$(cd "$1" && pwd)
. "$HERE/config.sh"
DIR=$(cd "${2:-$HERE}" && pwd)

[ -d "$DIR/_build/default/proof" ] \
  || { echo "no compiled proof in $DIR: run ./check.sh first" >&2; exit 1; }

echo "Start with:  From $LIB Require Statements Proof."
for t in $THEOREMS; do
  echo "  then e.g.:  Check $LIB.Proof.${t%%:*}.   Print Assumptions $LIB.Proof.${t%%:*}."
done
echo "Quit with:   Quit."
mkdir -p "$DIR/theories"
SUPPORT_SRC=""
SUPPORT_Q=""
if [ -d "$LAB_ROOT/support" ] && grep -qw support "$DIR/dune"; then
  mkdir -p "$DIR/support"
  SUPPORT_SRC="$LAB_ROOT/support"
  SUPPORT_Q="-Q _build/default/support Lab3.Support"
fi
# shellcheck disable=SC2086
exec docker run --rm -it --platform "$DOCKER_PLATFORM" --ulimit stack=-1:-1 \
  -u "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$DIR":/w -v "$REPO/theories":/w/theories:ro ${SUPPORT_SRC:+-v "$SUPPORT_SRC:/w/support:ro"} -w /w \
  --entrypoint rocq "$CHECKER" top -q \
  -Q _build/default/proof "$LIB" -Q _build/default/theories OSSVerify.Core $SUPPORT_Q
