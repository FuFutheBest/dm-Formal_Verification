#!/bin/sh
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
exec "$HERE/../../scripts/generate_proof.sh" "$HERE" "$@"
