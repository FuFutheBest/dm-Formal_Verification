# Makefile for 01-ubsan-bugfix (Task 1).
#
#   make              compile harness.c + student_fix.h, then check proof/Proof.v
#   make check        recompile harness.c + student_fix.h and check proof/Proof.v in Docker
#   make compile      compile harness.c + student_fix.h and print demo.ubsan disassembly
#   make top          open interactive rocq top on compiled proof
#   make clean        remove _build/ and generated/ (keeps student_fix.h and proof/Proof.v)
#   make generate     have an AI agent (AGENT=opencode|claude|codex|prep) prove in generated/

AGENT ?= opencode
OUT ?= generated
export CHECKER TOOLCHAIN REPO DOCKER_PLATFORM

.PHONY: all verify compile check check-generated generate top clean help

all: verify

verify:
	./check.sh

compile:
	./compile.sh

check:
	./check.sh

check-generated:
	./check.sh $(OUT)

generate:
	./generate_proof.sh $(AGENT) $(OUT)

top:
	./top.sh

clean:
	./clean.sh

help:
	@awk '/^#/ {print; next} {exit}' Makefile
