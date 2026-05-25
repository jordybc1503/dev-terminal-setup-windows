#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# install.sh — Apply the Windows developer terminal setup from Git Bash.
#
# Idempotent: re-running is safe; it only overwrites configs after backing up
# the existing ones.
# -----------------------------------------------------------------------------
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIGS="$REPO_ROOT/configs"
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

log()  { printf '\033[1;34m[*]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

# -------- 1. Tools via winget -------------------------------------------------
log "Installing CLI tools via winget (idempotent; existing installs are skipped)"

PACKAGES=(
    Starship.Starship
    junegunn.fzf
    sharkdp.bat
    sharkdp.fd
    ajeetdsouza.zoxide
    eza-community.eza
    dandavison.delta
    JesseDuffield.lazygit
    BurntSushi.ripgrep.MSVC
    jqlang.jq
    MikeFarah.yq
    JernejSimoncic.Wget
    zyedidia.micro
    aristocratos.btop4win
    GnuWin32.Tree
    GnuWin32.Make
    GitHub.cli
    DEVCOM.JetBrainsMonoNerdFont
)

for pkg in "${PACKAGES[@]}"; do
    if winget list --id "$pkg" --exact 2>/dev/null | grep -q "$pkg"; then
        ok "$pkg already installed"
    else
        log "Installing $pkg"
        winget install --id "$pkg" --silent --accept-source-agreements --accept-package-agreements >/dev/null 2>&1 \
            && ok "$pkg" \
            || warn "Failed to install $pkg (continuing)"
    fi
done

# -------- 2. Backup existing config files ------------------------------------
log "Backing up existing configs to $BACKUP"
mkdir -p "$BACKUP"

backup_file() {
    local src="$1"
    if [ -e "$src" ]; then
        local rel="${src#$HOME/}"
        local dest="$BACKUP/$rel"
        mkdir -p "$(dirname "$dest")"
        cp "$src" "$dest"
        ok "Backed up $rel"
    fi
}

backup_file "$HOME/.bashrc"
backup_file "$HOME/.bash_profile"
backup_file "$HOME/.gitconfig"
backup_file "$HOME/.gitignore_global"
backup_file "$HOME/.config/starship.toml"
backup_file "$HOME/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1"
WT_SETTINGS="$LOCALAPPDATA/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
[ -e "$WT_SETTINGS" ] && cp "$WT_SETTINGS" "$BACKUP/windows_terminal_settings.json" && ok "Backed up Windows Terminal settings"

# -------- 3. Install configs --------------------------------------------------
log "Installing configs from $CONFIGS"

mkdir -p "$HOME/.config" "$HOME/Documents/WindowsPowerShell"

cp "$CONFIGS/bashrc"             "$HOME/.bashrc"                && ok ".bashrc"
cp "$CONFIGS/bash_profile"       "$HOME/.bash_profile"          && ok ".bash_profile"
cp "$CONFIGS/starship.toml"      "$HOME/.config/starship.toml"  && ok ".config/starship.toml"
cp "$CONFIGS/gitignore_global"   "$HOME/.gitignore_global"      && ok ".gitignore_global"
cp "$CONFIGS/powershell_profile.ps1" "$HOME/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1" \
    && ok "PowerShell profile"

# Special-case gitconfig: don't overwrite if user has personal name/email
if [ -f "$HOME/.gitconfig" ] && grep -q '^[[:space:]]*email' "$HOME/.gitconfig"; then
    warn ".gitconfig already configured — skipping (apply changes manually if you want)"
else
    cp "$CONFIGS/gitconfig" "$HOME/.gitconfig" && ok ".gitconfig (remember to set user.name/email)"
fi

# Windows Terminal settings — only if WT is installed
if [ -d "$(dirname "$WT_SETTINGS")" ]; then
    cp "$CONFIGS/windows_terminal_settings.json" "$WT_SETTINGS" && ok "Windows Terminal settings"
fi

# -------- 4. Done -------------------------------------------------------------
ok "Done."
log "Backup of your previous configs is at: $BACKUP"
log "Close and reopen Windows Terminal to pick everything up."
