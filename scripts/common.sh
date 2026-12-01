# common.sh: shared environment, Docker image pins (offline jBox archive +
# upstream ghcr.io dual support), and dual-layout REPO resolution for CDM Lab 3.
#
# Image resolution priority:
#   1. Explicit CHECKER / TOOLCHAIN environment variable overrides.
#   2. Local offline tags imported via `make load-images` (cdm-lab3/*:2026).
#   3. Pinned upstream ghcr.io digests (`make pull-images`).

: "${LOCAL_CHECKER:=cdm-lab3/checker:2026}"
: "${LOCAL_TOOLCHAIN:=cdm-lab3/toolchain:2026}"
: "${UPSTREAM_CHECKER:=ghcr.io/theorem-labs/oss-fuzz-theorems-checker@sha256:dbe610615b7e22cf20e45ac04c0740b05ce9d1ad4211006abf546f845fc3f12f}"
: "${UPSTREAM_TOOLCHAIN:=ghcr.io/theorem-labs/oss-fuzz-theorems-toolchain@sha256:6a6b4816865c7ec61801ae0fcab6d9c81a599ffcb20616576a9c668abd8b0a7b}"
: "${DOCKER_PLATFORM:=linux/amd64}"

# Offline archive configuration (SJTU jBox / 交大云盘).
# Optional: set IMAGE_ARCHIVE_URL only for a direct curl-able HTTP file link.
: "${IMAGE_ARCHIVE_NAME:=cdm-lab3-images-2026.tar.gz}"
: "${IMAGE_SHARE_URL:=https://pan.sjtu.edu.cn/web/share/e6762e518f9c77d352a093d254adec52}"
: "${IMAGE_SHARE_CODE:=dm5q}"
: "${IMAGE_ARCHIVE_URL:=}"
: "${IMAGE_ARCHIVE_SHA256:=4becd2483def925b6c09243ce9c55e300be2b552ff08eba0477989612760e626}"

if [ -z "${CHECKER:-}" ]; then
  if command -v docker >/dev/null 2>&1 && docker image inspect "$LOCAL_CHECKER" >/dev/null 2>&1; then
    CHECKER="$LOCAL_CHECKER"
  else
    CHECKER="$UPSTREAM_CHECKER"
  fi
fi

if [ -z "${TOOLCHAIN:-}" ]; then
  if command -v docker >/dev/null 2>&1 && docker image inspect "$LOCAL_TOOLCHAIN" >/dev/null 2>&1; then
    TOOLCHAIN="$LOCAL_TOOLCHAIN"
  else
    TOOLCHAIN="$UPSTREAM_TOOLCHAIN"
  fi
fi

# Determine LAB_ROOT from HERE (the example folder, <LAB_ROOT>/examples/<task>).
: "${LAB_ROOT:=$(cd "$HERE/../.." && pwd)}"

if [ -z "${REPO:-}" ]; then
  if [ -f "$LAB_ROOT/theories/Shapes.v" ] && [ -f "$LAB_ROOT/toolchain/allowed-axioms.txt" ]; then
    REPO="$LAB_ROOT"
  elif [ -f "$LAB_ROOT/vendor/oss-verify/theories/Shapes.v" ] && [ -f "$LAB_ROOT/vendor/oss-verify/toolchain/allowed-axioms.txt" ]; then
    REPO="$LAB_ROOT/vendor/oss-verify"
  else
    echo "FAIL: cannot locate OSSVerify theories/ and toolchain/allowed-axioms.txt." >&2
    echo "Looked in: $LAB_ROOT and $LAB_ROOT/vendor/oss-verify" >&2
    echo "Set REPO=<oss-verify-proofs root or vendor/oss-verify>." >&2
    exit 2
  fi
fi

if [ ! -f "$REPO/theories/Shapes.v" ] || [ ! -f "$REPO/toolchain/allowed-axioms.txt" ]; then
  echo "FAIL: REPO=$REPO is missing theories/Shapes.v or toolchain/allowed-axioms.txt" >&2
  exit 2
fi

# Portable SHA-256 verification (supports both Linux sha256sum and older macOS shasum).
sha256_check() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c "$@"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c "$@"
  else
    echo "FAIL: neither sha256sum nor shasum found on PATH" >&2
    return 127
  fi
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    echo "FAIL: neither sha256sum nor shasum found on PATH" >&2
    return 127
  fi
}

# Standard deterministic RV64G freestanding compiler flags (no libc, no runtime).
: "${CFLAGS:=--target=riscv64-linux-musl -march=rv64g -mabi=lp64d -Os -ffreestanding -fno-builtin -fno-pic -fno-stack-protector -nostdlib -static -fuse-ld=lld -Wl,--build-id=none}"
: "${FLAGS_plain:=}"
: "${FLAGS_ubsan:=-fsanitize=undefined -fno-sanitize-recover=all -fsanitize-trap=all -fno-sanitize=function}"
