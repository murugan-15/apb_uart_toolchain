#!/usr/bin/env bash
# Pack a built toolchain prefix into this repository: parts/eda.tar.zst.NN (90 MB each, under GitHub's
# 100 MB file limit), SHA256SUMS over the parts, and MANIFEST (the installer commit and the tool versions
# the prefix reports). The source of truth stays the project's scripts/install_toolchain.sh; this cache only
# saves its 40-60 min build. Usage: ./pack.sh [PREFIX] [PROJECT_REPO]   (defaults /opt/eda ../apb_uart_subsystem)
set -euo pipefail
PREFIX=${1:-/opt/eda}
PROJ=${2:-$(dirname "$0")/../apb_uart_subsystem}
HERE=$(cd "$(dirname "$0")" && pwd)
rm -rf "$HERE/parts" && mkdir -p "$HERE/parts"
tar -C "$PREFIX" -cf - . | zstd -q -T0 -19 | split -b 90M -d - "$HERE/parts/eda.tar.zst."
(cd "$HERE/parts" && sha256sum eda.tar.zst.* >../SHA256SUMS)
{
  echo "prefix: $PREFIX"
  echo "installer: scripts/install_toolchain.sh at project commit $(git -C "$PROJ" rev-parse --short HEAD)"
  echo "installer sha256: $(sha256sum "$PROJ/scripts/install_toolchain.sh" | cut -d' ' -f1)"
  grep -E '^[A-Z0-9_]+_(TAG|VERSION|SHA|PART)=' "$PROJ/scripts/install_toolchain.sh"
  echo "--- versions reported by the packed tools ---"
  export PATH="$PREFIX/bin:$PATH"
  verilator --version; iverilog -V 2>&1 | sed -n 1p; yosys -V; yices --version | sed -n 1p; z3 --version
  svlint --version
  for t in sby mcy eqy uvm-verilator; do echo "$t $(cat "$PREFIX/share/$t/VERSION" 2>/dev/null || echo missing)"; done
  echo "openxc7 $(tr '\n' ' ' <"$PREFIX/openxc7/share/openxc7/VERSION" 2>/dev/null || echo missing)"
} >"$HERE/MANIFEST"
du -sh "$HERE/parts"; cat "$HERE/MANIFEST"
