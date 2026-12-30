<p align="center">
  <img src="assets/logo.png" alt="bloodguard logo" width="160" />
</p>

<h1 align="center">bloodguard</h1>

A pure-Blood implementation of [diffguard](https://github.com/sendilkumarn/diffguard): catches common dangerous actions by coding agents (Claude Code, OpenAI Codex CLI, and Antigravity) before they run.

It analyses what a command would *do* — so `rm -rf ./data`, `find ./data -delete`, and `bash -c "rm -rf ./data"` are all recognised as deleting `./data`. It runs locally with zero external network calls and no AI model.

## Build & Install

Requires the [Blood](https://blood-lang.org) toolchain (`blood >= 0.0.28`):

```sh
blood check
blood test
blood build --release -o bloodguard
```

Or install directly to `~/.local/bin/bloodguard`:

```sh
./install.sh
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
