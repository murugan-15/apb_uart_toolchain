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

The cloud environment's setup script runs `unpack.sh`, then the project's installer, which installs the apt and
pip dependencies, skips every tool already at its pinned version and rebuilds any tool whose pin changed.
