# -----------------------------------------------------------------------------
# install.ps1 — Apply the Windows developer terminal setup from PowerShell.
# Idempotent: re-running is safe; configs are backed up before being overwritten.
# -----------------------------------------------------------------------------

$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$Configs  = Join-Path $RepoRoot 'configs'
$Backup   = Join-Path $HOME (".config-backup-{0}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Log  { param([string]$m) Write-Host "[*] $m" -ForegroundColor Cyan }
function Ok   { param([string]$m) Write-Host "[+] $m" -ForegroundColor Green }
function Warn { param([string]$m) Write-Host "[!] $m" -ForegroundColor Yellow }

# --- 1. winget packages -----------------------------------------------------
Log "Installing CLI tools via winget"
$packages = @(
    'Starship.Starship',
    'junegunn.fzf',
    'sharkdp.bat',
    'sharkdp.fd',
    'ajeetdsouza.zoxide',
    'eza-community.eza',
    'dandavison.delta',
    'JesseDuffield.lazygit',
    'BurntSushi.ripgrep.MSVC',
    'jqlang.jq',
    'MikeFarah.yq',
    'JernejSimoncic.Wget',
    'zyedidia.micro',
    'aristocratos.btop4win',
    'GnuWin32.Tree',
    'GnuWin32.Make',
    'GitHub.cli',
    'DEVCOM.JetBrainsMonoNerdFont'
)
foreach ($pkg in $packages) {
    $installed = winget list --id $pkg --exact 2>$null | Select-String -Pattern $pkg -Quiet
    if ($installed) {
        Ok "$pkg already installed"
    } else {
        Log "Installing $pkg"
        try {
            winget install --id $pkg --silent --accept-source-agreements --accept-package-agreements | Out-Null
            Ok $pkg
        } catch {
            Warn "Failed: $pkg ($_)"
        }
    }
}

# --- 2. PSReadLine 2.4+ -----------------------------------------------------
Log "Ensuring PSReadLine >= 2.1 (for inline history prediction)"
$psrl = Get-Module PSReadLine -ListAvailable | Sort-Object Version -Descending | Select-Object -First 1
if ($psrl.Version -lt [version]'2.1.0') {
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser -ErrorAction SilentlyContinue | Out-Null
    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue
    Install-Module PSReadLine -Scope CurrentUser -Force -SkipPublisherCheck
    Ok "PSReadLine upgraded"
} else {
    Ok "PSReadLine $($psrl.Version) already current"
}

# --- 3. Backup --------------------------------------------------------------
Log "Backing up existing configs to $Backup"
New-Item -ItemType Directory -Path $Backup -Force | Out-Null

function Backup-File {
    param([string]$Src)
    if (Test-Path $Src) {
        $rel = $Src.Replace($HOME, '').TrimStart('\','/')
        $dest = Join-Path $Backup $rel
        New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force | Out-Null
        Copy-Item $Src $dest -Force
        Ok "Backed up $rel"
    }
}

Backup-File "$HOME\.bashrc"
Backup-File "$HOME\.bash_profile"
Backup-File "$HOME\.gitconfig"
Backup-File "$HOME\.gitignore_global"
Backup-File "$HOME\.config\starship.toml"
Backup-File "$HOME\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
$wtSettings = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtSettings) {
    Copy-Item $wtSettings (Join-Path $Backup 'windows_terminal_settings.json') -Force
    Ok "Backed up Windows Terminal settings"
}

# --- 4. Install configs -----------------------------------------------------
Log "Installing configs"
New-Item -ItemType Directory -Path "$HOME\.config" -Force | Out-Null
New-Item -ItemType Directory -Path "$HOME\Documents\WindowsPowerShell" -Force | Out-Null

Copy-Item "$Configs\bashrc"           "$HOME\.bashrc"                   -Force; Ok ".bashrc"
Copy-Item "$Configs\bash_profile"     "$HOME\.bash_profile"             -Force; Ok ".bash_profile"
Copy-Item "$Configs\starship.toml"    "$HOME\.config\starship.toml"     -Force; Ok ".config\starship.toml"
Copy-Item "$Configs\gitignore_global" "$HOME\.gitignore_global"         -Force; Ok ".gitignore_global"
Copy-Item "$Configs\powershell_profile.ps1" "$HOME\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1" -Force
Ok "PowerShell profile"

# Special-case .gitconfig
if ((Test-Path "$HOME\.gitconfig") -and (Select-String -Path "$HOME\.gitconfig" -Pattern '^\s*email' -Quiet)) {
    Warn ".gitconfig already configured — skipping"
} else {
    Copy-Item "$Configs\gitconfig" "$HOME\.gitconfig" -Force
    Ok ".gitconfig (remember to set user.name/email)"
}

if (Test-Path (Split-Path $wtSettings -Parent)) {
    Copy-Item "$Configs\windows_terminal_settings.json" $wtSettings -Force
    Ok "Windows Terminal settings"
}

Ok "Done."
Log "Backup of your previous configs is at: $Backup"
Log "Close and reopen Windows Terminal to pick everything up."
