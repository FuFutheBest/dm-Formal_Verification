#!/bin/sh
# load_images.sh: load the offline Docker image archive downloaded from
# SJTU jBox (交大云盘) or another mirror.
#
# Usage:
#   sh scripts/load_images.sh [path/to/cdm-lab3-images-2026.tar.gz]
#   make load-images
#   make load-images FILE=~/Downloads/cdm-lab3-images-2026.tar.gz
#   make load-images URL=<direct-download-url>
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
LAB_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
HERE="$LAB_ROOT/examples/00-demo"
. "$SCRIPT_DIR/common.sh"

if ! command -v docker >/dev/null 2>&1; then
  echo "FAIL: 'docker' not found on PATH. Please install Docker Desktop / Docker Engine first." >&2
  exit 2
fi
if ! docker info >/dev/null 2>&1; then
  echo "FAIL: Docker daemon is not running or current user lacks permission." >&2
  echo "  - macOS / Windows: start Docker Desktop." >&2
  echo "  - Linux / Ubuntu VM: sudo systemctl enable --now docker && sudo usermod -aG docker \"\$USER\" && newgrp docker" >&2
  exit 2
fi

ARCHIVE="${1:-${FILE:-}}"
DOWNLOAD_URL="${URL:-$IMAGE_ARCHIVE_URL}"

if [ -z "$ARCHIVE" ]; then
  for cand in \
    "$LAB_ROOT/$IMAGE_ARCHIVE_NAME" \
    "$LAB_ROOT/../$IMAGE_ARCHIVE_NAME" \
    "$HOME/Downloads/$IMAGE_ARCHIVE_NAME"
  do
    if [ -f "$cand" ]; then
      ARCHIVE="$cand"
      break
    fi
  done
fi

# Also check Windows Downloads when running inside WSL 2.
if [ -z "$ARCHIVE" ] && [ -d /mnt/c/Users ]; then
  for cand in /mnt/c/Users/*/Downloads/"$IMAGE_ARCHIVE_NAME"; do
    if [ -f "$cand" ]; then
      ARCHIVE="$cand"
      break
    fi
  done
fi

if [ -z "$ARCHIVE" ] && [ -n "$DOWNLOAD_URL" ]; then
  ARCHIVE="$LAB_ROOT/$IMAGE_ARCHIVE_NAME"
  echo "== Downloading $IMAGE_ARCHIVE_NAME from $DOWNLOAD_URL"
  if command -v curl >/dev/null 2>&1; then
    curl -fL -C - --progress-bar -o "$ARCHIVE" "$DOWNLOAD_URL"
  elif command -v wget >/dev/null 2>&1; then
    wget -c -O "$ARCHIVE" "$DOWNLOAD_URL"
  else
    echo "FAIL: neither curl nor wget found on PATH." >&2
    exit 2
  fi
fi

if [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
  cat >&2 <<EOF
FAIL: offline Docker image archive not found: ${ARCHIVE:-$IMAGE_ARCHIVE_NAME}

请先从交大云盘下载 ${IMAGE_ARCHIVE_NAME}（约 2.3 GB，无需手动解压）：
  链接:   ${IMAGE_SHARE_URL}
  提取码: ${IMAGE_SHARE_CODE}

下载后执行以下命令之一导入镜像：

  make load-images FILE=/path/to/${IMAGE_ARCHIVE_NAME}

或将 ${IMAGE_ARCHIVE_NAME} 放在 lab3-starter/ 目录或 ~/Downloads/ 目录后直接运行：

  make load-images

（若本地网络可直接访问 ghcr.io，也可改用：make pull-images）
EOF
  exit 1
fi

echo "== Found image archive: $ARCHIVE"

if [ -n "$IMAGE_ARCHIVE_SHA256" ] && [ "${SKIP_SHA256:-0}" != "1" ]; then
  echo "== Verifying SHA-256 checksum (set SKIP_SHA256=1 to skip)"
  ACTUAL_SHA=$(sha256_file "$ARCHIVE")
  if [ "$ACTUAL_SHA" != "$IMAGE_ARCHIVE_SHA256" ]; then
    echo "FAIL: SHA-256 mismatch for $ARCHIVE" >&2
    echo "  expected: $IMAGE_ARCHIVE_SHA256" >&2
    echo "  actual:   $ACTUAL_SHA" >&2
    echo "下载可能未完成或文件损坏，请重新下载后再试。" >&2
    exit 1
  fi
  echo "   SHA-256 OK"
fi

echo "== Loading Docker images (this may take ~30–60s)..."
docker load -i "$ARCHIVE"

docker image inspect "$LOCAL_CHECKER" >/dev/null 2>&1 \
  || { echo "FAIL: $LOCAL_CHECKER was not loaded from $ARCHIVE" >&2; exit 1; }
docker image inspect "$LOCAL_TOOLCHAIN" >/dev/null 2>&1 \
  || { echo "FAIL: $LOCAL_TOOLCHAIN was not loaded from $ARCHIVE" >&2; exit 1; }

echo "== Verified local images:"
echo "   CHECKER:   $LOCAL_CHECKER"
echo "   TOOLCHAIN: $LOCAL_TOOLCHAIN"
echo "OK: offline Docker images loaded successfully. Next step: make demo"
