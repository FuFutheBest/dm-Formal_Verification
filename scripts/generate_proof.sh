#!/bin/sh
# generate_proof.sh: prepare a clean workspace and optionally run an AI agent
# (claude, codex, or opencode) to generate proof/Proof.v, then verify with check.sh.
#
#   scripts/generate_proof.sh <example-dir> <claude|codex|opencode|prep> [OUT]
set -eu

if [ $# -lt 2 ]; then
  echo "usage: $0 <example-dir> claude|codex|opencode|prep [OUT]" >&2
  exit 2
fi
HERE=$(cd "$1" && pwd)
AGENT="$2"
. "$HERE/config.sh"
OUT="${3:-$HERE/generated}"

case "$AGENT" in
  claude|codex|opencode|prep) ;;
  *) echo "usage: $0 <example-dir> claude|codex|opencode|prep [OUT]" >&2; exit 2 ;;
esac
if [ -e "$OUT" ]; then
  echo "$OUT already exists: remove it, or name another directory" >&2
  exit 1
fi

echo "== copying the problem (without $PROOF_FILES) to $OUT"
mkdir -p "$OUT/proof/images"
OUT=$(cd "$OUT" && pwd)
cp "$HERE/$SRC" "$HERE/SHA256SUMS" "$HERE/dune-project" "$HERE/dune-workspace" "$HERE/dune" "$OUT"/
[ -n "${BUGFIX_HEADER:-}" ] && [ -f "$HERE/$BUGFIX_HEADER" ] && cp "$HERE/$BUGFIX_HEADER" "$OUT"/
for m in $MODES; do
  cp "$HERE/$BIN.$m" "$OUT"/
  [ -f "$HERE/$BIN.$m.s" ] && cp "$HERE/$BIN.$m.s" "$OUT"/
done
cp "$HERE/proof/dune" "$HERE/proof/Statements.v" "$HERE/proof/Images.v" "$OUT/proof/"
[ -f "$HERE/proof/Lab3Support.v" ] && cp "$HERE/proof/Lab3Support.v" "$OUT/proof/"
cp "$HERE/proof/images/dune" "$OUT/proof/images/"
cp -r "$REPO/theories" "$OUT/theories"
if [ -d "$LAB_ROOT/support" ] && grep -qw support "$HERE/dune"; then
  cp -r "$LAB_ROOT/support" "$OUT/support"
fi
[ -d "$REPO/docs" ] && cp -r "$REPO/docs" "$OUT/repo-docs"

echo "== extracting LPS sources from $CHECKER to $OUT/lps-src"
mkdir -p "$OUT/lps-src"
docker run --rm --platform "$DOCKER_PLATFORM" -u "$(id -u):$(id -g)" \
  -v "$OUT/lps-src":/o --entrypoint sh "$CHECKER" -c \
  'cd /home/opam/.opam/4.14/lib/coq/user-contrib/LinuxProcessSemantics && find . -name "*.v" | tar cf - -T - | tar xf - -C /o'

GOALS=""
for t in $THEOREMS; do
  GOALS="$GOALS
  Theorem ${t%%:*} : Statements.${t#*:}."
done

PROMPT="You are in $OUT. It holds $DESCRIPTION
(static riscv64 ELF; see SHA256SUMS), and proof/Statements.v with the
statements to prove.

Write proof/Proof.v, and any helper .v files it needs in proof/, so that it
proves, in Rocq 9.2, about these exact binaries:$GOALS
End Proof.v with Print Assumptions for each theorem.

Rules: do not change proof/Statements.v, proof/Images.v,
any dune file, the C source or the binaries. No Admitted, admit, Axiom or Parameter.

Reading: the statement shapes are in theories/Shapes.v (with theories/Images.v);
LPS and LinuxProcessSemantics.Common sources are in lps-src/.
Proof.v can import $LIB.Statements, $LIB.Images, OSSVerify.Core,
LinuxProcessSemantics, and LinuxProcessSemantics.Common.
$HINT

Building and checking: the ONLY way to build or check the proof is:
  $HERE/check.sh $OUT
Do not run docker, dune, rocq or coqc yourself, and do not pull images.
You are done when that command prints OK."

if [ "$AGENT" = "prep" ]; then
  printf '%s\n' "$PROMPT" > "$OUT/PROMPT.txt"
  echo "Workspace prepared in $OUT (prompt saved to $OUT/PROMPT.txt)."
  exit 0
fi

echo "== running $AGENT in $OUT"
case "$AGENT" in
  claude)
    (cd "$OUT" && claude -p "$PROMPT" \
       --allowedTools "Bash($HERE/check.sh:*)" Edit Write) ;;
  codex)
    codex exec -C "$OUT" --skip-git-repo-check -s danger-full-access "$PROMPT" ;;
  opencode)
    (cd "$OUT" && opencode run "$PROMPT") ;;
esac

echo "== the agent has finished; checking its proof independently"
"$HERE/check.sh" "$OUT"
