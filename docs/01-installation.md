# 01 — Installation

All CLI tools install through **`winget`**, the Windows package manager that ships with Windows 11. No admin rights are required for most packages (they install to your user profile).

## Verify winget exists

```bash
winget --version
```

If missing, install **App Installer** from the Microsoft Store.

## Install everything at once

From any shell:

```bash
winget install --id Starship.Starship                  # cross-shell prompt
winget install --id junegunn.fzf                       # fuzzy finder
winget install --id sharkdp.bat                        # better cat (syntax highlight)
winget install --id sharkdp.fd                         # better find
winget install --id ajeetdsouza.zoxide                 # smart cd
winget install --id eza-community.eza                  # better ls (icons + git)
winget install --id dandavison.delta                   # syntax-highlighted git diff
winget install --id JesseDuffield.lazygit              # git TUI
winget install --id BurntSushi.ripgrep.MSVC            # ripgrep (rg)
winget install --id jqlang.jq                          # JSON processor
winget install --id MikeFarah.yq                       # YAML/JSON processor
winget install --id JernejSimoncic.Wget                # wget
winget install --id zyedidia.micro                     # modern terminal editor
winget install --id aristocratos.btop4win              # htop-like system monitor
winget install --id GnuWin32.Tree                      # tree
winget install --id GnuWin32.Make                      # GNU make
winget install --id GitHub.cli                         # gh
winget install --id DEVCOM.JetBrainsMonoNerdFont       # Nerd Font for prompt icons
```

Common flags you'll see in the scripts:

- `--silent` — no UI prompts
- `--accept-source-agreements --accept-package-agreements` — non-interactive acceptance

## Already-bundled tools

Git Bash (which Git for Windows ships) already includes:

| Tool | What it is |
|---|---|
| `git`, `ssh`, `scp`, `curl` | Standard dev tooling |
| `bash` 5.x | The shell itself |
| `nano`, `vim`, `less` | Terminal editors / pager |
| `grep`, `sed`, `awk`, `find`, `xargs` | GNU coreutils |
| `tar`, `gzip`, `zip`, `unzip` | Archive tools |
| `python` (if Python is on PATH) | Yours from python.org / Microsoft Store |

You don't need to re-install any of these.

## Where do binaries end up?

| Source | Install path | On PATH? |
|---|---|---|
| Most winget packages | `%LOCALAPPDATA%\Microsoft\WinGet\Links\` (shim) | ✓ automatically |
| Starship | `C:\Program Files\starship\bin\` | ✓ added by installer |
| GnuWin32 (`tree`, `make`) | `C:\Program Files (x86)\GnuWin32\bin\` | ✗ manually added by `.bashrc` / PS profile |
| Git Bash bundled | `C:\Program Files\Git\usr\bin\` and `\mingw64\bin\` | ✓ inside Git Bash |

The `bashrc` / `powershell_profile.ps1` in this repo prepend the missing dirs to PATH.

## Verify after install

Open a new shell and run:

```bash
for t in starship fzf bat fd zoxide eza delta lazygit rg jq yq wget micro btop tree make nano vim gh; do
    command -v "$t" >/dev/null && echo "[OK]  $t" || echo "[MISS] $t"
done
```

Every line should say `[OK]`. If any say `[MISS]`, the binary isn't on PATH — most often this means a fresh shell hasn't been opened since install (PATH is read only on shell start).

→ next: **[02-windows-terminal.md](02-windows-terminal.md)**
