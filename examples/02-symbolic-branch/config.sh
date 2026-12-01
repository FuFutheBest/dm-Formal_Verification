# config.sh: settings for 02-symbolic-branch.
: "${HERE:=$(cd "$(dirname "$0")" && pwd)}"
. "$HERE/../../scripts/common.sh"

SRC=demo.c
BIN=demo
MODES="plain ubsan"

LIB=Task2
THEOREMS="plain_halts_holds:plain_halts ubsan_halts_holds:ubsan_halts"

PROOF_FILES="Proof.v"
DESCRIPTION="a freestanding C program demo.c that reads two int32 inputs (x, y) via read(0, buf, 8), checks y > 0 && x != 0, computes z = (x < 0) ? y : x, and asserts z > 0"
HINT="Only the three lemmas between BEGIN TASK 2 PROOFS and END TASK 2 PROOFS in proof/Proof.v need proofs; the rest of the file is already proved. Available lemmas are listed in appendix B of lab-manual.pdf."
