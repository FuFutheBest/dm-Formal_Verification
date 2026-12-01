# config.sh: settings for 01-ubsan-bugfix (Task 1).
: "${HERE:=$(cd "$(dirname "$0")" && pwd)}"
. "$HERE/../../scripts/common.sh"

SRC=harness.c
BUGFIX_HEADER=student_fix.h
BIN=demo
MODES="plain ubsan"

LIB=Task1
THEOREMS="plain_halts_holds:plain_halts ubsan_halts_holds:ubsan_halts"

PROOF_FILES="Proof.v"
DESCRIPTION="a freestanding C harness harness.c (immutable) testing safe_div, safe_mod and safe_abs from student_fix.h (editable) against the specification in its header comment, with plain and UBSan builds"
HINT="Find every undefined behavior in student_fix.h (compare demo.plain.s and demo.ubsan.s, and the specification in harness.c), fix them, then verify both compiled binaries with exits_c + vm_compute + halts_of_exits_c and a sufficient fuel."
