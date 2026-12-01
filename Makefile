# CDM 2026 Lab 3: Formal Verification of RISC-V Binaries with Rocq & LPS
#
# Quickstart:
#   make load-images [FILE=...]       load offline Docker images archive (from SJTU jBox)
#   make pull-images                  pull pinned CHECKER + TOOLCHAIN directly from ghcr.io
#   make demo                         verify warm-up example (00-demo)
#   make check TASK=01                check a single task (aliases: 00/01/02/demo)
#   make grade                        check all tasks and show a PASS/FAIL summary
#   make handin                       package whitelisted Proof.v & student_fix.h into handin.zip
#   make clean                        clean _build/ and handin.zip (preserves Proof.v & student_fix.h)

PYTHON       ?= python3
TASK         ?=
FILE         ?=
URL          ?=
CHECKER_ONLY ?= 0

.DEFAULT_GOAL := help

.PHONY: help load-images pull-images demo check grade handin clean

help:
	@echo "CDM 2026 Lab 3 — Available targets:"
	@echo "  make load-images [FILE=..] Load offline Docker archive from SJTU jBox (recommended)"
	@echo "  make pull-images           Pull pinned CHECKER + TOOLCHAIN directly from ghcr.io"
	@echo "  make demo                  Verify warm-up example (examples/00-demo)"
	@echo "  make check TASK=<task>     Verify one task (00/01/02/demo) with full output"
	@echo "  make grade                 Run all tasks and display a PASS/FAIL summary"
	@echo "  make handin                Package submission files (Proof.v & student_fix.h) into handin.zip"
	@echo "  make clean                 Remove _build/, generated/, and handin.zip (keeps Proof.v & student_fix.h)"

load-images:
	@FILE="$(FILE)" URL="$(URL)" sh scripts/load_images.sh

pull-images:
	@LAB_ROOT="$(CURDIR)" sh -c ' \
	  set -eu; \
	  HERE="$(CURDIR)/examples/00-demo"; \
	  . "$(CURDIR)/scripts/common.sh"; \
	  echo "== Pulling CHECKER ($$DOCKER_PLATFORM): $$UPSTREAM_CHECKER"; \
	  docker pull --platform "$$DOCKER_PLATFORM" "$$UPSTREAM_CHECKER"; \
	  docker tag "$$UPSTREAM_CHECKER" "$$LOCAL_CHECKER"; \
	  if [ "$(CHECKER_ONLY)" != "1" ]; then \
	    echo "== Pulling TOOLCHAIN ($$DOCKER_PLATFORM): $$UPSTREAM_TOOLCHAIN"; \
	    docker pull --platform "$$DOCKER_PLATFORM" "$$UPSTREAM_TOOLCHAIN"; \
	    docker tag "$$UPSTREAM_TOOLCHAIN" "$$LOCAL_TOOLCHAIN"; \
	  fi'

demo:
	@sh scripts/grade.sh 00-demo

grade:
	@sh scripts/grade.sh $(TASK)

check: grade

handin:
	@$(PYTHON) scripts/handin.py

clean:
	@for d in examples/00-demo examples/01-ubsan-bugfix examples/02-symbolic-branch; do \
	  if [ -d "$$d" ]; then \
	    sh scripts/clean.sh "$$d"; \
	    if [ -d "$$d/support" ]; then rmdir "$$d/support" 2>/dev/null || true; fi; \
	  fi; \
	done
	@rm -rf handin.zip scripts/__pycache__
	@echo "Clean complete (all proof/Proof.v and student_fix.h files preserved)."
