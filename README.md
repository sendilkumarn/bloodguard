<p align="center">
  <img src="assets/logo.png" alt="bloodguard logo" width="160" />
</p>

<h1 align="center">bloodguard</h1>

A pure-Blood implementation of [diffguard](https://github.com/sendilkumarn/diffguard): catches common dangerous actions by coding agents (Claude Code, OpenAI Codex CLI, and Antigravity) before they run.

It analyses what a command would *do* — so `rm -rf ./data`, `find ./data -delete`, and `bash -c "rm -rf ./data"` are all recognised as deleting `./data`. It runs locally with zero external network calls and no AI model.

## Installation

### Quick Install (macOS & Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/sendilkumarn/bloodguard/main/install.sh | sh
```

Installs the latest prebuilt release binary (with SHA-256 verification) to `~/.local/bin/bloodguard`. To track the rolling nightly build instead:

```sh
BLOODGUARD_VERSION=nightly curl -fsSL https://raw.githubusercontent.com/sendilkumarn/bloodguard/main/install.sh | sh
```

### npm / npx

```sh
npx @sendilkumarn/bloodguard explain 'rm -rf ./data'
# or install globally
npm install -g @sendilkumarn/bloodguard
```

### mise / ubi

```sh
mise use -g ubi:sendilkumarn/bloodguard
```

### macOS

- **Homebrew** (tap or local formula in [packaging/homebrew/bloodguard.rb](packaging/homebrew/bloodguard.rb)):
  ```sh
  brew install sendilkumarn/tap/bloodguard
  ```
- **macOS `.pkg` installer**: download `bloodguard-<version>-macos-arm64.pkg` from [GitHub Releases](https://github.com/sendilkumarn/bloodguard/releases), or build locally with `sh packaging/macos/build-pkg.sh`.

### Linux

- **Debian / Ubuntu (`.deb`)**: download `bloodguard_<version>_<arch>.deb` from Releases and run `sudo apt install ./bloodguard_*.deb` (or build with `sh packaging/linux/build-deb.sh`).
- **Fedora / RHEL / openSUSE (`.rpm`)**: download the `.rpm` from Releases and run `sudo dnf install ./bloodguard-*.rpm` (or build with `sh packaging/linux/build-rpm.sh`).
- **Arch Linux (AUR)**: use [packaging/linux/aur/PKGBUILD](packaging/linux/aur/PKGBUILD) (source) or [packaging/linux/aur/PKGBUILD-bin](packaging/linux/aur/PKGBUILD-bin) (prebuilt binary) with `makepkg -si`.
- **AppImage**: build a portable AppImage with `sh packaging/linux/build-appimage.sh`.

### Flatpak

Download `bloodguard-<version>-x86_64.flatpak` from Releases and install:

```sh
flatpak install --user bloodguard-*.flatpak
flatpak run io.github.sendilkumarn.bloodguard --help
```

Or build from [packaging/flatpak/io.github.sendilkumarn.bloodguard.yml](packaging/flatpak/io.github.sendilkumarn.bloodguard.yml) using `flatpak-builder`.

### Snap

Build and install from [snap/snapcraft.yaml](snap/snapcraft.yaml):

```sh
snapcraft pack
sudo snap install --classic --dangerous bloodguard_*.snap
```

### Nix

```sh
nix run github:sendilkumarn/bloodguard -- --help
```

### Container (GHCR / Docker / Podman)

```sh
docker run --rm ghcr.io/sendilkumarn/bloodguard:latest explain 'rm -rf ./data'
```

Or build locally from [Containerfile](Containerfile):

```sh
docker build -f Containerfile -t bloodguard .
```

### Verifying Release Provenance

Every release artifact and container image is signed with [GitHub Artifact Attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations):

```sh
gh attestation verify bloodguard-*.tar.gz -R sendilkumarn/bloodguard
```

### Build from Source

Requires the [Blood](https://blood-lang.org) toolchain (`blood >= 0.0.30`):

```sh
blood check
blood test
blood build --release -o bloodguard
```

Or install directly from a local checkout to `~/.local/bin/bloodguard`:

```sh
./install.sh --from-source
```

## Commands

| Command | What it does |
|---|---|
| `bloodguard scan [--agent claude\|codex\|agy\|all] [--mode ...] [--compare FILE] [--privacy] [--json]` | Audits past agent sessions without modifying anything |
| `bloodguard explain '<command>'` | Shows what a shell command would do and how each mode judges it |
| `bloodguard ports [--all] [--json]` | Lists open TCP ports and attributes them to coding agents |
| `bloodguard init [--agent claude\|codex\|agy\|all] [--project] [--mode ...] [--dry-run]` | Connects `bloodguard` hooks to your coding agents |
| `bloodguard uninstall [--agent claude\|codex\|agy\|all] [--project]` | Disconnects `bloodguard` hooks |
| `bloodguard doctor [--agent ...] [--json]` | Verifies rules and agent hook health |
| `bloodguard log [-n N]` | Shows recent asked/blocked decisions |
| `bloodguard check [--agent claude\|codex\|agy]` | Live `PreToolUse` hook (reads JSON on stdin, fails closed) |

## Rules

User rules live in `~/.config/bloodguard/rules.toml` (falling back to `~/.config/diffguard/rules.toml` if present):

```toml
mode = "balanced"

trust = ["cargo", "npm"]

[rules]
force_push = "block"
opens_port = "ask"

[[allow]]
rule = "delete_outside"
paths = ["~/.cache/**", "~/.cargo/registry/**"]

[[allow]]
rule = "publish"
commands = ["gh release"]
```

Project repositories may include a `.bloodguard.toml` (or `.diffguard.toml`) with `mode` and `[rules]` — it can only tighten rules, never relax them (`trust` and `[[allow]]` are rejected in project files).

## Core Invariants

1. **Never answer "allow".** Silence is the weakest verdict.
2. **Fail closed.** Any error in `check` blocks (exit code `2` for Claude/Codex, `{"decision":"deny",...}` for Antigravity).
3. **Unknown stays unknown.** Unresolvable values become a `HOLE` rather than being guessed.
4. **Pure analysis core.** `effects/`, `rules/`, and `decide/` never touch disk, network, or clock — script reads arrive via Blood's `ScriptReader` service.
5. **Bounded work.** Parser depth, step count, nesting depth, and input sizes are strictly bounded.

## License

Apache-2.0
