# config.sh: settings for 00-demo (warm-up example).
: "${HERE:=$(cd "$(dirname "$0")" && pwd)}"
. "$HERE/../../scripts/common.sh"

SRC=demo.c
BIN=demo
MODES="plain ubsan"

LIB=Demo
THEOREMS="plain_halts_holds:plain_halts ubsan_halts_holds:ubsan_halts"

PROOF_FILES="Proof.v"
DESCRIPTION="a C program demo.c that computes a = 2, b = a + 3, c = a * b and
asserts c == 10, and its two builds demo.plain and demo.ubsan (UBSan in trap
mode)"
HINT=""
