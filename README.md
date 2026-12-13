# APB UART Linux toolchain cache

A prebuilt copy of the pinned open-source EDA toolchain that the project's `scripts/install_toolchain.sh`
(murugan-15/APB_UART_subsystem) builds into `/opt/eda` in 40-60 min. It exists only to save that build in each
fresh cloud container (owner's decision, 2026-11-30). The installer stays the source of truth: the versions
are its pins, and a result counts as evidence only on those pinned versions.

Use this archive for disposable Linux sessions that need the pins. Native macOS development and
notes-only sessions can omit it. GitHub Actions has its own verified cache. The manifest records
the installer used to pack the archive; check the current pins and use the current installer to
verify the restored environment before collecting evidence.

- `pack.sh [PREFIX] [PROJECT_REPO]`: after a build, splits `PREFIX` into `parts/` (90 MB each), writes
  `SHA256SUMS` and `MANIFEST` (installer commit and hash, the pins, the versions the tools report). Repack
  whenever a pin in the installer changes.
- `unpack.sh [PREFIX]`: checks every part against `SHA256SUMS` (refuses a damaged cache), then unpacks.

The archive prebuilds Verilator, Icarus Verilog, Yosys, SymbiYosys (`sby`), Yices, Z3, `mcy`, `eqy`, `svlint`,
`uvm-verilator`, and the optional Gate 10 openXC7 tools (`nextpnr-xilinx` and Project X-Ray). `MANIFEST` records
their pins and reported versions; it does not inventory Python packages.

Restore on Linux from the two repositories, running each command in its stated checkout:

```sh
# in the apb_uart_toolchain checkout
sudo ./unpack.sh /opt/eda

# in the APB_UART_subsystem checkout
sudo scripts/install_toolchain.sh /opt/eda
```

`unpack.sh` verifies the archive checksums and extracts the prebuilt tools; if `zstd` is missing, it installs that
system package. The project installer remains the source of truth: it installs its pinned apt build/runtime
dependencies, `z3-solver`, and the exact Python packages in [`requirements-tools.txt`](https://github.com/murugan-15/APB_UART_subsystem/blob/main/requirements-tools.txt), verifies the restored tools, skips pins that already match and rebuilds mismatches. The Python set includes SystemRDL/PeakRDL, slang (`pyslang`), FuseSoC/Edalize, WaveDrom, REUSE with `charset-normalizer`, and Ruff. Use the installer from the project repository root; its `--verify` mode is read-only.
