# Changelog

All notable changes to `bloodguard` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-30

Initial release of **bloodguard**, a pure-Blood implementation of [diffguard](https://github.com/sendilkumarn/diffguard) that catches common dangerous actions by coding agents (Claude Code, OpenAI Codex CLI, and Antigravity) before they run.

### Added
- **Pure analysis core**: shell AST parser, glob/path normalization, effect extractor, rule engine, and decision core with zero disk, network, or clock side effects (script reads arrive via Blood's `ScriptReader` service).
- **CLI commands**: `scan` (including `--compare`, `--privacy`, `--json`), `explain`, `ports`, `init`, `uninstall`, `doctor`, `log`, and live `check` (`PreToolUse` hook, fail-closed).
- **Agent integrations**: Claude Code, OpenAI Codex CLI, and Antigravity (`agy`) hook adapters and session scanners.
- **Rules & allowances**: user rules at `~/.config/bloodguard/rules.toml` (falling back to `~/.config/diffguard/rules.toml`) and project-level `.bloodguard.toml` tightening.
- **Multi-platform packaging & release channels**:
  - Prebuilt release binaries for Linux (`x86_64`, `aarch64`) and macOS (`aarch64`) with `SHA256SUMS.txt` and GitHub Artifact Attestations.
  - Native packages: Linux `.deb`, `.rpm`, Flatpak bundle, Snap (`snapcraft.yaml`), Arch AUR (`PKGBUILD` / `PKGBUILD-bin`), AppImage, macOS `.pkg`, Homebrew tap formula, Nix flake, and multi-arch GHCR container images (`ghcr.io/sendilkumarn/bloodguard`).
  - Universal installer (`install.sh`), npm/npx wrapper (`@sendilkumarn/bloodguard`), `mise`/`ubi` support, and rolling `nightly` prereleases.
