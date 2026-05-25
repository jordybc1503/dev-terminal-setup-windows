# Windows Developer Terminal Setup

A reproducible, step-by-step guide for turning a fresh Windows 11 install into a Linux/Ubuntu-feeling developer terminal, using **Windows Terminal + Git Bash + PowerShell**, modern CLI tools, the Starship prompt, and Catppuccin Mocha as the color theme.

This is what's in here:

```
.
├── README.md                ← you are here (start here)
├── docs/                    ← detailed walkthroughs
│   ├── 01-installation.md
│   ├── 02-windows-terminal.md
│   ├── 03-shell-configs.md
│   ├── 04-git-setup.md
│   └── 05-tools-reference.md
├── configs/                 ← ready-to-copy config files
│   ├── bashrc
│   ├── bash_profile
│   ├── starship.toml
│   ├── gitconfig
│   ├── gitignore_global
│   ├── powershell_profile.ps1
│   └── windows_terminal_settings.json
└── scripts/                 ← one-shot installers
    ├── install.sh           ← from Git Bash
    └── install.ps1          ← from PowerShell
```

## What you get

| Piece | What it does |
|---|---|
| **Windows Terminal** | Modern terminal with tabs, panes, themes; default profile = Git Bash |
| **Git Bash** (MSYS2) | Linux-like shell with bash 5.2, GNU coreutils, ssh, curl, etc. |
| **PowerShell 5.1** | Customized with PSReadLine 2.4+ (inline history prediction) |
| **Starship** | Cross-shell two-line prompt with git / language / docker context |
| **Catppuccin Mocha** | Color scheme applied to terminal, prompt, and `fzf` |
| **JetBrainsMono NF** | Nerd Font with all glyphs the prompt needs |
| **Modern CLI tools** | eza, bat, fd, fzf, zoxide, ripgrep, delta, lazygit, jq, yq, wget, tree, make, micro, nano, btop, gh |
| **Persistent pwd** | Last directory is restored on next session (across bash + PowerShell, shared file) |

## Quick start (TL;DR)

From an elevated **PowerShell**:

```powershell
cd $HOME\Desktop\Codes\dev-terminal-setup-windows
.\scripts\install.ps1
```

Or from **Git Bash**:

```bash
cd ~/Desktop/Codes/dev-terminal-setup-windows
bash scripts/install.sh
```

The script will:
1. Install all CLI tools via `winget`
2. Install the JetBrainsMono Nerd Font
3. Back up your existing config files (`.bashrc`, `.gitconfig`, Windows Terminal `settings.json`, etc.) to `~/.config-backup-<timestamp>/`
4. Copy the configs in `configs/` to their final destinations
5. Bootstrap PSReadLine on the PowerShell side

When it finishes, **close and reopen Windows Terminal** and you're done.

## Manual install (preferred — actually understand the setup)

Read the docs in order:

1. **[01-installation.md](docs/01-installation.md)** — install all CLI tools via winget
2. **[02-windows-terminal.md](docs/02-windows-terminal.md)** — set the default shell, font, colors
3. **[03-shell-configs.md](docs/03-shell-configs.md)** — bash + PowerShell profiles, aliases, persistence
4. **[04-git-setup.md](docs/04-git-setup.md)** — gitconfig, delta, useful aliases
5. **[05-tools-reference.md](docs/05-tools-reference.md)** — cheat sheet of all installed tools

## Customization knobs

- **Color theme**: edit `configs/starship.toml` (hex colors in each `[section]`) and the `Catppuccin Mocha` scheme block in `configs/windows_terminal_settings.json`. A `Tokyo Night` scheme is also included; switch by changing `colorScheme` under `profiles.defaults`.
- **Font**: change `font.face` in `windows_terminal_settings.json`. Any Nerd Font works.
- **Add a per-machine override**: drop extra bash into `~/.bashrc.local` — it's sourced last and not tracked here.

## Opt-out / undo

The install script backs up overwritten files. To undo:

```bash
ls ~/.config-backup-*           # find your backup directory
cp ~/.config-backup-<ts>/.bashrc ~/    # restore individually
```

## Why these specific tools

- **eza over ls**: shows git status per file, icons, and groups directories first
- **bat over cat**: syntax-highlighted, paged output
- **fd over find**: 5–10× faster, sensible defaults, respects `.gitignore`
- **ripgrep over grep**: order-of-magnitude faster, respects `.gitignore`
- **zoxide over cd**: type a partial name, jump to most-used match
- **fzf**: Ctrl-R for history, Ctrl-T for files, Alt-C for dirs
- **delta**: side-by-side syntax-highlighted git diffs
- **starship**: single config, identical prompt across bash + PowerShell
- **lazygit**: terminal UI for git — fast for stage/commit/branch ops

## Credits

- [Starship](https://starship.rs/)
- [Catppuccin](https://catppuccin.com/)
- [Nerd Fonts](https://www.nerdfonts.com/)
