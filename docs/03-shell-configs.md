# 03 — Shell configs (bash + PowerShell)

This setup covers both shells so the experience is consistent: same prompt, same aliases, same color scheme, shared last-directory state.

## Bash (Git Bash, MSYS2)

### Files

| File | Role |
|---|---|
| `~/.bash_profile` | Sourced by login shells; just calls `.bashrc` |
| `~/.bashrc` | The actual config — sourced every interactive shell |
| `~/.config/starship.toml` | Prompt theme |
| `~/.bashrc.local` *(optional)* | Per-machine overrides; sourced last and not tracked in this repo |

### What `.bashrc` does (top to bottom)

1. **PATH** — prepends:
   - `%LOCALAPPDATA%\Microsoft\WinGet\Links` (winget shims)
   - `C:\Program Files\starship\bin`
   - `C:\Program Files (x86)\GnuWin32\bin` (for `tree`, `make`)
   - `$HOME/bin`, `$HOME/.local/bin`
2. **Locale / editor** — UTF-8 everywhere, `EDITOR=code --wait`
3. **History** — 50k lines, dedup, timestamps, real-time sync across sessions via `PROMPT_COMMAND`
4. **Shell options** — autocd, globstar, nocaseglob, etc.
5. **`less` / man-page colors** — TERMCAP variables make man pages and `less` colorful
6. **Aliases** — navigation (`..`, `...`), listing (`ls→eza`), `cat→bat`, git shortcuts, docker, npm
7. **Functions** — `mkcd`, `extract`, `fcd` (fuzzy cd), `fco` (fuzzy git checkout)
8. **fzf** — `FZF_DEFAULT_OPTS` with Catppuccin colors, `fd` as backing finder, key bindings sourced
9. **zoxide** — initialized, then `cd` is aliased to `z`
10. **Starship** — `eval "$(starship init bash)"`
11. **Pwd persistence** — saves `$PWD` to a shared file on every prompt; restores on startup
12. **Local override** — sources `~/.bashrc.local` if it exists

### Pwd persistence — how it works

```bash
__LAST_PWD_FILE="${LOCALAPPDATA:-$HOME/.local}/PowerShell/last_pwd.txt"

# Restore on startup
__saved_pwd=$(cat "$__LAST_PWD_FILE")
__saved_pwd=$(cygpath -u "$__saved_pwd")   # C:\foo → /c/foo
cd "$__saved_pwd"

# Save on every prompt (survives X-button kill)
__save_pwd() { cygpath -w "$PWD" > "$__LAST_PWD_FILE"; }
PROMPT_COMMAND="__save_pwd${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
```

Same file is read/written by the PowerShell profile (in Windows path format), so closing a bash tab in `/c/foo/bar` and opening a PowerShell tab lands you in `C:\foo\bar`.

Skip for one session: `SKIP_RESTORE_PWD=1 bash`.

### Key aliases

| Alias | Expands to |
|---|---|
| `ll` / `la` / `lt` | `eza -l --git`, `eza -la --git`, `eza --tree --level=2` |
| `gs` / `gco` / `gcb` | `git status -sb`, `git checkout`, `git checkout -b` |
| `gl` / `gll` | One-line graph log (last 20 / all branches) |
| `gp` / `gpl` | `git push` / `git pull --rebase --autostash` |
| `lg` | `lazygit` (TUI) |
| `cd <name>` | `z <name>` (via zoxide — fuzzy match recent dirs) |
| `cat` | `bat --paging=never --style=plain` |
| `find` | `fd` |
| `path` | Prints PATH one entry per line |
| `reload` | Re-sources `.bashrc` |

### Useful functions

```bash
mkcd dir/sub      # make a dir tree and cd into it
extract foo.tgz   # auto-pick the right unpacker
fcd               # fuzzy-pick a directory and cd into it
fco               # fuzzy-pick a git branch and check it out
```

## PowerShell (5.1)

### Files

| File | Role |
|---|---|
| `$PROFILE` (= `~\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`) | The profile |

### What the PS profile does

1. **Last-pwd restore on start** — reads the same shared file the bash side writes
2. **PATH prepends** — same dirs as bash, in PowerShell syntax
3. **`$EDITOR = 'code --wait'`**
4. **PSReadLine** — version-gated; enables `PredictionSource History` (ghost-text autocomplete) on PSReadLine ≥ 2.1
5. **Aliases** — same names as bash (`gs`, `gco`, `gp`…) but implemented as PowerShell functions (since PS aliases can't take args)
6. **zoxide** — `Invoke-Expression (zoxide init powershell)`
7. **Starship** — `Invoke-Expression (&starship init powershell)`
8. **Pwd-persisting prompt wrapper** — wraps whatever `prompt` function Starship installed, writes the file on each render
9. **Save-on-graceful-exit** — backup via `Register-EngineEvent PowerShell.Exiting`

### PSReadLine upgrade

PSReadLine 2.0 ships with Windows PowerShell 5.1 and lacks `PredictionSource`. Upgrade to ≥ 2.1:

```powershell
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser
Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
Install-Module PSReadLine -Scope CurrentUser -Force -SkipPublisherCheck
```

The profile auto-detects which features are available and only enables what the current version supports — safe to run on any PSReadLine version.

### PowerShell function aliases

```powershell
function gs   { git status -sb $args }
function gco  { git checkout $args }
function gl   { git log --oneline --graph --decorate -20 $args }
function ll   { eza -l --group-directories-first --icons=auto --git $args }
function lg   { lazygit $args }
function mkcd { param([string]$p) New-Item -ItemType Directory -Path $p -Force | Out-Null; Set-Location $p }
```

→ next: **[04-git-setup.md](04-git-setup.md)**
