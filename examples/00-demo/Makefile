# Makefile for 00-demo (example).
#
#   make              compile (verify SHA256SUMS), then check proof/Proof.v
#   make check        check proof/Proof.v with Rocq inside Docker
#   make compile      compile demo.c into demo.plain & demo.ubsan, verify SHA256SUMS
#   make top          open interactive rocq top on compiled proof
#   make clean        remove _build/ and generated/ (keeps proof/Proof.v)
#   make clean-proof  also remove proof/Proof.v
#   make generate     have an AI agent (AGENT=opencode|claude|codex|prep) prove from scratch

AGENT ?= opencode
OUT ?= generated
export CHECKER TOOLCHAIN REPO DOCKER_PLATFORM

.PHONY: all verify compile check check-generated generate top clean clean-proof help

all: verify

verify:
	./compile.sh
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

clean-proof:
	./clean.sh --proof

help:
	@awk '/^#/ {print; next} {exit}' Makefile
