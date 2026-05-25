# CLAUDE.md

This file gives Claude Code (and other LLM-based assistants) the context needed to help users adapt, fix, or extend this repo.

## What this repo is

A **reproducible developer terminal setup for Windows 11**: documentation + ready-to-copy config files + idempotent install scripts. The end state is Windows Terminal running Git Bash (or PowerShell) with the Starship prompt, Catppuccin Mocha theme, JetBrainsMono Nerd Font, and a curated set of modern CLI tools.

This repo is **documentation, not code**. There is nothing to build or test. Edits are mostly to Markdown, shell/PowerShell scripts, and config files.

## Repo layout

```
.
├── README.md                                  Top-level overview & quick start
├── CLAUDE.md                                  This file
├── .gitignore
├── docs/
│   ├── 01-installation.md                     winget package list
│   ├── 02-windows-terminal.md                 Windows Terminal settings explained
│   ├── 03-shell-configs.md                    bash + PowerShell profiles explained
│   ├── 04-git-setup.md                        .gitconfig + delta + aliases
│   └── 05-tools-reference.md                  Cheat sheet of every installed tool
├── configs/                                   Ready-to-copy dotfiles
│   ├── bashrc                                 → ~/.bashrc
│   ├── bash_profile                           → ~/.bash_profile
│   ├── starship.toml                          → ~/.config/starship.toml
│   ├── gitconfig                              → ~/.gitconfig  (name/email placeholders)
│   ├── gitignore_global                       → ~/.gitignore_global
│   ├── powershell_profile.ps1                 → $PROFILE
│   └── windows_terminal_settings.json         → %LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
└── scripts/
    ├── install.sh                             One-shot install from Git Bash
    └── install.ps1                            One-shot install from PowerShell
```

Docs in `docs/` are linearly numbered so a reader can go top-to-bottom. `configs/` files are 1:1 copies of the dotfiles installed on the author's machine, with PII (name/email in `gitconfig`) replaced by placeholders.

## Target environment

- **OS**: Windows 11 (build 22000+; tested on 26200)
- **Package manager**: `winget` (ships with Windows 11)
- **Terminal**: Microsoft Windows Terminal (Store edition)
- **Shells**: Git Bash (MSYS2, bundled with Git for Windows) and Windows PowerShell 5.1
- **Optional**: WSL Ubuntu — preserved as a profile but not the default

The setup deliberately targets **Windows-native** dev workflows. WSL is supported but not required. There is no Linux/macOS variant of this repo.

## Conventions

### Markdown style

- Sentence-case headings (`# Installation`, not `# INSTALLATION`)
- Fenced code blocks with language tag (`bash`, `powershell`, `ini`, `json`, `toml`)
- Hyperlinks between docs use relative paths (`[02-windows-terminal.md](02-windows-terminal.md)`)
- Short paragraphs, lots of tables for parallel lists (tool → purpose)

### Shell scripts (`scripts/install.sh`)

- `set -euo pipefail`
- Three helper functions: `log`, `ok`, `warn` (color-coded)
- All destructive operations are **preceded by a timestamped backup** to `~/.config-backup-<ts>/`
- `winget install` is wrapped with `winget list --id <pkg>` check to make installs idempotent
- Special-case for `.gitconfig`: do not overwrite if `user.email` is already set

### PowerShell script (`scripts/install.ps1`)

- `$ErrorActionPreference = 'Stop'`
- Same `Log` / `Ok` / `Warn` color helpers
- PSReadLine upgrade logic: bootstrap NuGet provider, trust PSGallery, install `PSReadLine` to `CurrentUser` scope

### Configs

- Bash: standard POSIX-ish, but uses `bash` features (`[[`, `${VAR:+...}`, arrays); explicitly bash-only
- PowerShell: targets PowerShell 5.1 syntax (no `??`, no ternary, no `?.`) so it works in the Windows-bundled shell. PowerShell 7 also runs it fine.
- Starship config: TOML, follows the order recommended in <https://starship.rs/config/>

## Things that frequently need editing

| Want to … | Edit |
|---|---|
| Change color theme | `configs/starship.toml` + the `schemes` block in `configs/windows_terminal_settings.json` |
| Change font / size | `font.face` / `font.size` in `windows_terminal_settings.json` |
| Add a winget package | `scripts/install.sh` + `scripts/install.ps1` (both `PACKAGES` arrays) + a row in `docs/01-installation.md` |
| Add a bash alias | `configs/bashrc` — group with related aliases, prefer adding to the existing `# --- Aliases: …` sections rather than creating new ones |
| Add a PS function alias | `configs/powershell_profile.ps1` — bash aliases that take args are implemented as PS functions, not `Set-Alias` |
| Change the default profile | `defaultProfile` in `windows_terminal_settings.json` (GUID `{00000000-0000-0000-ba54-000000000002}` = Git Bash, `{0d2f46da-…}` = WSL Ubuntu, `{61c54bbd-…}` = PowerShell) |

## Non-obvious decisions

1. **Pwd persistence uses a single file shared across bash + PowerShell** (`%LOCALAPPDATA%\PowerShell\last_pwd.txt`). Bash writes Windows-style paths via `cygpath -w`; PS writes them natively. Each shell on startup reads the file (bash converts back via `cygpath -u`), so closing a bash tab in `/c/foo` and opening a PS tab lands you in `C:\foo`.

2. **Pwd save happens on every prompt**, not just on shell exit. The exit handler was unreliable because closing Windows Terminal with the X button SIGKILLs the shell before traps / `Register-EngineEvent PowerShell.Exiting` can run.

3. **Bash `PROMPT_COMMAND` is built with `${PROMPT_COMMAND:+;$PROMPT_COMMAND}`** — never with a trailing `;`. A trailing `; ` collides with zoxide's append-with-leading-`;` and produces `;;` (case-statement token) → bash syntax error on every prompt.

4. **`_ZO_DOCTOR=0`** is exported before `zoxide init` because both Starship and the pwd-save hook intentionally append to `PROMPT_COMMAND` after zoxide. zoxide's doctor warns about this; it's harmless.

5. **PSReadLine version gate**: PowerShell 5.1 bundles PSReadLine 2.0, which lacks `-PredictionSource`. The profile checks `(Get-Module PSReadLine).Version` and only sets `-PredictionSource History` / `-PredictionViewStyle ListView` if ≥ 2.1 / ≥ 2.2 respectively, so the profile is safe regardless of which PSReadLine version loads.

6. **Starship + pwd-persistence interaction in PowerShell**: the PS profile *wraps* whatever `prompt` function is installed at the bottom of the profile. Starship installs its own `prompt`, so the wrapper has to run after `starship init powershell`. Order matters — the wrapper block is the **last** thing in the profile.

7. **GnuWin32 vs MSYS2 binaries**: `tree` and `make` come from `GnuWin32.*` winget packages, which install to `C:\Program Files (x86)\GnuWin32\bin\` and do **not** add themselves to PATH. Both shell configs prepend this directory.

8. **`configs/gitconfig` is sanitized**: `user.name = Your Name` and `user.email = your.email@example.com` are placeholders. `install.sh`/`install.ps1` **skip overwriting** `~/.gitconfig` if the user already has an email set, so the personal config on the install machine is preserved.

## When updating this repo

- After changing any config in `configs/`, update the matching section in `docs/` if behaviour changed
- After adding a tool, update **three** places: install scripts, `docs/01-installation.md`, `docs/05-tools-reference.md`
- The "verify after install" command at the bottom of `docs/01-installation.md` lists every tool — keep that loop in sync with what's installed
- Don't commit personal `user.name`/`user.email` to `configs/gitconfig` — `install.sh` has a safeguard but the repo file itself must keep placeholders
- Test `install.sh` end-to-end on a clean Windows VM before tagging a release; the backup-then-overwrite logic is the most error-prone part

## What this repo does not cover

- WSL setup / configuration
- Linux or macOS terminal setup
- IDE configuration (VS Code settings, extensions) — only the `EDITOR=code --wait` link
- Language toolchains (Node version management, Python venvs, Rust toolchain) — only confirms what's installed, doesn't install runtimes
- AWS / cloud CLI setup (potential future addition)
- SSH key generation / agent setup (potential future addition)
