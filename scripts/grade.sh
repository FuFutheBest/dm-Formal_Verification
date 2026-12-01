#!/bin/sh
# grade.sh: run the checks of every task of CDM 2026 Lab 3 and summarize PASS/FAIL.
#
# Usage:
#   scripts/grade.sh                    check 00-demo and the 2 tasks
#   scripts/grade.sh 00-demo            check a single task with live output
#   scripts/grade.sh 01                 aliases: 00|demo, 01|1|task1, 02|2|task2
#   TASK=01-ubsan-bugfix scripts/grade.sh
#   VERBOSE=1 scripts/grade.sh          show full check.sh logs in full-grade mode
#   STRICT=1 scripts/grade.sh           exit 1 if any task fails
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
LAB_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
EXAMPLES_DIR="$LAB_ROOT/examples"

REQ="${1:-${TASK:-all}}"
VERBOSE="${VERBOSE:-0}"
STRICT="${STRICT:-0}"

resolve_task() {
  case "$1" in
    all|"")
      echo "all" ;;
    00|0|demo|00-demo)
      echo "00-demo" ;;
    01|1|task1|01-ubsan-bugfix)
      echo "01-ubsan-bugfix" ;;
    02|2|task2|02-symbolic-branch)
      echo "02-symbolic-branch" ;;
    *)
      echo "ERROR: unknown task '$1'." >&2
      echo "Valid tasks: all, 00-demo (00/demo), 01-ubsan-bugfix (01/task1), 02-symbolic-branch (02/task2)." >&2
      exit 2 ;;
  esac
}

task_points() {
  case "$1" in
    00-demo)             echo 0 ;;
    01-ubsan-bugfix)     echo 40 ;;
    02-symbolic-branch)  echo 60 ;;
    *)                   echo 0 ;;
  esac
}

task_label() {
  case "$1" in
    00-demo)             echo "demo" ;;
    01-ubsan-bugfix)     echo "task 1" ;;
    02-symbolic-branch)  echo "task 2" ;;
    *)                   echo "task" ;;
  esac
}

check_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "FAIL: 'docker' not found on PATH. Please install Docker Desktop / Docker Engine." >&2
    exit 2
  fi
  if ! docker info >/dev/null 2>&1; then
    echo "FAIL: Docker daemon is not running. Start Docker Desktop (or dockerd) and retry." >&2
    exit 2
  fi
}

print_failure_hints() {
  t="$1"
  if [ "$t" = "01-ubsan-bugfix" ]; then
    cat >&2 <<EOF

Troubleshooting hints for $t:
  - Ensure Docker is running and both CHECKER and TOOLCHAIN images are loaded (make load-images or make pull-images).
  - Only edit student_fix.h and proof/Proof.v (do NOT edit harness.c, SHA256SUMS, proof/Statements.v, proof/Images.v, or support/).
  - Do NOT use inline assembly, preprocessor directives (#include/#define/#undef), or forbidden builtins in student_fix.h.
  - Ensure proof/Proof.v contains no Admitted, admit, or custom Axiom.
  - Debug interactively inside the Rocq container: cd examples/$t && ./top.sh
EOF
  else
    cat >&2 <<EOF

Troubleshooting hints for $t:
  - Ensure Docker is running and images are loaded (make load-images or make pull-images).
  - Do NOT edit demo.c, binaries, SHA256SUMS, proof/Statements.v, proof/Images.v, or support/.
  - Ensure proof/Proof.v contains no Admitted, admit, or custom Axiom.
  - Debug interactively inside the Rocq container: cd examples/$t && ./top.sh
EOF
  fi
}

TARGET=$(resolve_task "$REQ")
check_docker

# ---------------------------------------------------------------------------
# Single-task mode: stream full check.sh output directly and return its status
# ---------------------------------------------------------------------------
if [ "$TARGET" != "all" ]; then
  TDIR="$EXAMPLES_DIR/$TARGET"
  PTS=$(task_points "$TARGET")
  if [ ! -d "$TDIR" ]; then
    echo "FAIL: task directory not found: $TDIR" >&2
    exit 1
  fi
  if [ ! -x "$TDIR/check.sh" ] && [ ! -f "$TDIR/check.sh" ]; then
    echo "FAIL: check.sh not found in $TDIR" >&2
    exit 1
  fi

  START=$(date +%s)
  status=0
  sh "$TDIR/check.sh" || status=$?
  ELAPSED=$(( $(date +%s) - START ))

  echo "----------------------------------------------------------------"
  if [ "$status" -eq 0 ]; then
    printf "Result: %s  PASS  [%ds]\n" "$TARGET" "$ELAPSED"
    exit 0
  else
    printf "Result: %s  FAIL  [%ds]\n" "$TARGET" "$ELAPSED" >&2
    print_failure_hints "$TARGET"
    exit 1
  fi
fi

# ---------------------------------------------------------------------------
# Full grade mode: run the demo and the 2 tasks
# ---------------------------------------------------------------------------
FAILED_TASKS=""
SUMMARY_FILE=$(mktemp)
trap 'rm -f "$SUMMARY_FILE"' EXIT

for t in 00-demo 01-ubsan-bugfix 02-symbolic-branch; do
  TDIR="$EXAMPLES_DIR/$t"
  PTS=$(task_points "$t")
  LBL=$(task_label "$t")

  if [ ! -d "$TDIR" ]; then
    printf "  [%-6s] %-20s  %-7s    -\n" "$LBL" "$t" "MISSING" >> "$SUMMARY_FILE"
    if [ "$PTS" -gt 0 ]; then
      FAILED_TASKS="$FAILED_TASKS $t"
    fi
    continue
  fi

  LOG=$(mktemp)
  START=$(date +%s)
  status=0
  sh "$TDIR/check.sh" >"$LOG" 2>&1 || status=$?
  ELAPSED=$(( $(date +%s) - START ))

  if [ "$VERBOSE" = "1" ]; then
    echo "=== $t ==="
    cat "$LOG"
  fi

  if [ "$status" -eq 0 ] && grep -q '^OK:' "$LOG"; then
    printf "  [%-6s] %-20s  %-7s  %3ds\n" "$LBL" "$t" "PASS" "$ELAPSED" >> "$SUMMARY_FILE"
  else
    FAIL_REASON=$(grep -E '^FAIL:|Error:' "$LOG" | head -n 1 || true)
    printf "  [%-6s] %-20s  %-7s  %3ds\n" "$LBL" "$t" "FAIL" "$ELAPSED" >> "$SUMMARY_FILE"
    if [ -n "$FAIL_REASON" ]; then
      printf "           -> %s\n" "$FAIL_REASON" >> "$SUMMARY_FILE"
    fi
    if [ "$PTS" -gt 0 ]; then
      FAILED_TASKS="$FAILED_TASKS $t"
    fi
  fi
  rm -f "$LOG"
done

echo "================================================================"
echo "CDM 2026 Lab 3 Local Check Summary"
echo "================================================================"
cat "$SUMMARY_FILE"
echo "================================================================"

if [ -n "$FAILED_TASKS" ]; then
  echo ""
  echo "Hints:"
  for ft in $FAILED_TASKS; do
    echo "  - Inspect full output: make check TASK=$ft"
  done
  echo "  - Edit only proof/Proof.v (and student_fix.h for 01-ubsan-bugfix)."
  echo "  - Do not modify demo.c, harness.c, Statements.v, Images.v, SHA256SUMS, or support/."
  echo "  - Ensure there is no Admitted, admit, or custom Axiom."
  if [ "$STRICT" = "1" ]; then
    exit 1
  fi
fi

exit 0
