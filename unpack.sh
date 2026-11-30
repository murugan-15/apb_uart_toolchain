#!/usr/bin/env bash
# Unpack the cached toolchain into PREFIX after checking every part against SHA256SUMS; refuses (exit 1) on a
# mismatch, so a damaged cache is never used. Then run the project's installer, which installs the apt and pip
# dependencies, skips each tool already at its pinned version and rebuilds any whose pin changed.
# Usage (as root): ./unpack.sh [PREFIX]   (default /opt/eda)
set -euo pipefail
PREFIX=${1:-/opt/eda}
HERE=$(cd "$(dirname "$0")" && pwd)
(cd "$HERE/parts" && sha256sum -c --quiet ../SHA256SUMS)
command -v zstd >/dev/null || { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq zstd; }
mkdir -p "$PREFIX"
cat "$HERE"/parts/eda.tar.zst.* | zstd -q -d | tar -C "$PREFIX" -xf -
echo "unpacked the toolchain cache into $PREFIX"
