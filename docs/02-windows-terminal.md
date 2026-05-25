# 02 — Windows Terminal

Windows Terminal is the host that draws the window, manages tabs/panes, sets the color scheme, and picks which shell to run inside. It comes pre-installed on Windows 11.

## Open the settings file

In Windows Terminal: **Ctrl+,** → click the gear icon → "Open JSON file".

Or directly:

```
%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
```

The file in this repo (`configs/windows_terminal_settings.json`) is a known-good full replacement.

## What the config does

### Default profile = Git Bash

```json
"defaultProfile": "{00000000-0000-0000-ba54-000000000002}"
```

The GUID points to the Git Bash profile defined further down. Opening a new tab opens Git Bash. PowerShell, CMD, Azure Cloud Shell and WSL Ubuntu remain available from the `+` dropdown.

The Git Bash profile uses:

```json
"commandline": "\"C:\\Program Files\\Git\\bin\\bash.exe\" -li",
"startingDirectory": "%USERPROFILE%"
```

- `-l` = login shell (sources `~/.bash_profile`)
- `-i` = interactive

### Font

```json
"font": {
    "face": "JetBrainsMono NFM",
    "size": 11
}
```

`NFM` = "Nerd Font Mono" — fixed-width, with all the icons Starship needs.

### Color scheme

```json
"colorScheme": "Catppuccin Mocha"
```

Catppuccin Mocha is defined in the `schemes` block. A second scheme, `Tokyo Night`, is also defined — switch by changing the `colorScheme` value.

### Other defaults applied to every profile

```json
"copyOnSelect": true,            // selecting text copies it (Linux-style)
"opacity": 95,                   // 5% see-through window
"padding": "12, 12, 12, 12",     // breathing room from window edges
"cursorShape": "filledBox",
"scrollbarState": "hidden",      // hide scrollbar (still scrollable)
"historySize": 50000             // lines of scrollback per tab
```

### Custom keybindings

| Keys | Action |
|---|---|
| `Ctrl+T` | New tab |
| `Ctrl+W` | Close tab |
| `Ctrl+Shift+P` | Command palette |
| `Ctrl+Shift+F` | Find in terminal |
| `Alt+Shift+D` | Auto-split current pane (Windows Terminal default) |
| `Alt+Shift+Plus` | Split vertical |
| `Alt+Shift+Minus` | Split horizontal |
| `Ctrl+C` / `Ctrl+V` | Copy / paste |

These keep Linux-terminal habits where they make sense, while keeping Windows-standard `Ctrl+C` (Windows Terminal is smart — `Ctrl+C` copies when something is selected, sends `SIGINT` otherwise).

## Apply the config

Either:

1. **Manual**: open the Windows Terminal settings file (path above) and paste the contents of `configs/windows_terminal_settings.json`.

2. **Via script**: from this repo's root,
   ```bash
   cp configs/windows_terminal_settings.json \
      "$LOCALAPPDATA/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
   ```

3. **Via PowerShell**:
   ```powershell
   Copy-Item configs\windows_terminal_settings.json `
       "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" -Force
   ```

Restart Windows Terminal to see the changes. Some keybindings may need a full close + reopen (not just a new tab).

## Troubleshooting

- **Prompt icons show as boxes / question marks** → font isn't loaded. Restart Windows Terminal; if it persists, confirm the Nerd Font is installed (`winget list DEVCOM.JetBrainsMonoNerdFont`).
- **"Catppuccin Mocha not found"** → settings.json didn't update. Confirm the file path; on first save, Windows Terminal also writes a sibling `state.json` — don't touch that one.
- **Want to keep WSL as default** → change `defaultProfile` back to the Ubuntu GUID `{0d2f46da-8750-5cd9-884c-d4d2a3160a00}`.

→ next: **[03-shell-configs.md](03-shell-configs.md)**
