#!/bin/sh
# check.sh: independently check a proof of proof/Statements.v with Rocq 9.2
# inside the pinned CHECKER Docker image.
#
#   scripts/check.sh <example-dir> [target-dir]
#
# Prints OK and exits 0 only if all 5 checks pass:
#   1. target-dir's binaries match SHA256SUMS;
#   2. target-dir/proof/Statements.v and Images.v match <example-dir>'s unchanged;
#   3. `dune build` succeeds inside $CHECKER (with trusted $REPO/theories mounted :ro);
#   4. in `rocq top`, every required theorem in config.sh type-checks against its
#      exact statement in Statements.v;
#   5. `Print Assumptions` lists only axioms in $REPO/toolchain/allowed-axioms.txt.
set -eu

if [ $# -lt 1 ]; then
  echo "usage: $0 <example-dir> [target-dir]" >&2
  exit 2
fi
HERE=$(cd "$1" && pwd)
. "$HERE/config.sh"
DIR=$(cd "${2:-$HERE}" && pwd)

fail() { echo "FAIL: $*" >&2; exit 1; }

echo "== $DIR"
if [ -n "${BUGFIX_HEADER:-}" ]; then
  [ -f "$DIR/$BUGFIX_HEADER" ] || fail "there is no $BUGFIX_HEADER"
  if [ "$DIR" != "$HERE" ]; then
    cmp -s "$DIR/$SRC" "$HERE/$SRC" \
      || fail "$SRC differs from $HERE/$SRC"
    cmp -s "$DIR/SHA256SUMS" "$HERE/SHA256SUMS" \
      || fail "SHA256SUMS differs from $HERE/SHA256SUMS"
  fi
  (cd "$DIR" && sha256_check --quiet SHA256SUMS) \
    || fail "$SRC does not match SHA256SUMS (do not modify $SRC)"
  echo "== static check on $BUGFIX_HEADER"
  python3 - "$DIR/$BUGFIX_HEADER" <<'PY' || fail "forbidden construct in $BUGFIX_HEADER"
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
src = re.sub(r"/\*.*?\*/", " ", src, flags=re.S)
src = re.sub(r"//[^\n]*", " ", src)
patterns = [
    ("preprocessor directive (#include/#define/#undef)", re.compile(r"#\s*(?:include|define|undef)\b")),
    ("inline assembly (asm/__asm)", re.compile(r"\b(?:__asm__|__asm|asm)\b")),
    ("ecall", re.compile(r"\becall\b")),
    ("builtin trap/unreachable", re.compile(r"\b(?:__builtin_trap|__builtin_unreachable)\b")),
    ("harness symbol (_start/sys_exit)", re.compile(r"\b(?:_start|sys_exit)\b")),
]
for label, pat in patterns:
    if pat.search(src):
        print(f"forbidden {label} found in {sys.argv[1]}", file=sys.stderr)
        sys.exit(1)
PY
  echo "== compiling $SRC + $BUGFIX_HEADER with $TOOLCHAIN"
  CMDS=""
  for m in $MODES; do
    eval "f=\$FLAGS_$m"
    CMDS="$CMDS clang $CFLAGS $f $SRC -o $BIN.$m && llvm-objdump -d $BIN.$m > $BIN.$m.s &&"
  done
  docker run --rm --platform "$DOCKER_PLATFORM" -u "$(id -u):$(id -g)" \
    -v "$DIR":/w -w /w --entrypoint sh "$TOOLCHAIN" -c "$CMDS true" \
    || fail "compilation of $SRC + $BUGFIX_HEADER failed"
else
  (cd "$DIR" && sha256_check --quiet SHA256SUMS) \
    || fail "the binaries do not match SHA256SUMS"
fi
cmp -s "$DIR/proof/Statements.v" "$HERE/proof/Statements.v" \
  || fail "proof/Statements.v differs from $HERE/proof/Statements.v"
cmp -s "$DIR/proof/Images.v" "$HERE/proof/Images.v" \
  || fail "proof/Images.v differs from $HERE/proof/Images.v"
[ -f "$DIR/proof/Proof.v" ] \
  || fail "there is no proof/Proof.v"

# Build the fresh rocq top certification script (never read from student files).
TOP="From $LIB Require Statements Proof."
for t in $THEOREMS; do
  TOP="$TOP
Check $LIB.Proof.${t%%:*}.
Print $LIB.Statements.${t#*:}.
Definition check_${t%%:*} : $LIB.Statements.${t#*:} := $LIB.Proof.${t%%:*}."
done
TOP="$TOP
Set Printing Fully Qualified."
for t in $THEOREMS; do
  TOP="$TOP
Print Assumptions $LIB.Proof.${t%%:*}."
done

echo "== dune build with $CHECKER"
mkdir -p "$DIR/theories"
SUPPORT_SRC=""
SUPPORT_Q=""
if [ -d "$LAB_ROOT/support" ] && grep -qw support "$DIR/dune"; then
  mkdir -p "$DIR/support"
  SUPPORT_SRC="$LAB_ROOT/support"
  SUPPORT_Q="-Q _build/default/support Lab3.Support"
fi
LOG=$(mktemp)
CERT_NAME=".check_cert.$$.tmp"
CERT="$DIR/$CERT_NAME"
cleanup() { rm -f "$LOG" "$CERT"; }
trap cleanup EXIT

status=0
# shellcheck disable=SC2086
docker run --rm --platform "$DOCKER_PLATFORM" --ulimit stack=-1:-1 \
  -u "$(id -u):$(id -g)" -e HOME=/tmp -e TOP="$TOP" \
  -v "$DIR":/w -v "$REPO/theories":/w/theories:ro ${SUPPORT_SRC:+-v "$SUPPORT_SRC:/w/support:ro"} -w /w \
  --entrypoint sh "$CHECKER" -c "
    ulimit -s unlimited
    dune build || exit 10
    printf '%s\n' \"\$TOP\" | rocq top -q -w -all -Q _build/default/proof $LIB -Q _build/default/theories OSSVerify.Core $SUPPORT_Q \
      > /w/$CERT_NAME 2>&1" >"$LOG" 2>&1 || status=$?

grep -v -E '^Defined [A-Za-z_0-9]+_seg_bytes|^elf_snapshot:|^Axioms:|^ |^[A-Za-z_][A-Za-z0-9_.]* :|^Closed under' "$LOG" || true
case $status in
  0) ;;
  10) fail "Rocq did not accept the proof (errors above)" ;;
  *) fail "docker exited with status $status" ;;
esac

echo "== rocq top"
sed 's/^\(Rocq < \)*//' "$CERT" \
  | grep -v -E '^\[Loading ML file|^Welcome to Rocq|^Skipping rcfile|^Fetching opaque proofs|^$' \
  | awk '/Axioms:|Closed under the global context/ {exit} {print "  " $0}' || true
if grep -q '^Error' "$CERT"; then
  fail "a theorem is missing or does not prove its statement (rocq top above)"
fi

echo "== axioms the theorems depend on"
bad=0
for ax in $(grep -E "^[A-Za-z_][A-Za-z0-9_.']* :" "$CERT" | sed 's/ :.*//' | sort -u); do
  if grep -qx "$ax" "$REPO/toolchain/allowed-axioms.txt"; then
    echo "  allowed: $ax"
  else
    echo "  NOT ALLOWED: $ax"
    bad=1
  fi
done
grep -q 'Closed under the global context' "$CERT" \
  && echo "  (none for some theorem: closed under the global context)"
[ $bad -eq 0 ] || fail "a theorem depends on an axiom outside toolchain/allowed-axioms.txt"

echo "OK: Rocq accepted $(for t in $THEOREMS; do printf '%s ' "${t%%:*}"; done)with exactly the statements in proof/Statements.v, and only allowed axioms."
