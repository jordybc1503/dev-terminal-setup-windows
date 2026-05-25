# ---------------------------------------------------------------------------
# Persist the working directory across PowerShell sessions
#
# On exit  : the current directory is written to $LastPwdFile.
# On start : if the saved directory still exists, jump back to it.
#
# Disable for a single session by setting $env:SKIP_RESTORE_PWD = "1"
# before launching PowerShell.
# ---------------------------------------------------------------------------

$LastPwdFile = Join-Path $env:LOCALAPPDATA 'PowerShell\last_pwd.txt'

# Make sure the parent directory exists (first run).
$LastPwdDir = Split-Path $LastPwdFile -Parent
if (-not (Test-Path $LastPwdDir)) {
    New-Item -ItemType Directory -Path $LastPwdDir -Force | Out-Null
}

# Restore the last directory on startup.
if (-not $env:SKIP_RESTORE_PWD -and (Test-Path $LastPwdFile)) {
    $saved = (Get-Content $LastPwdFile -Raw -ErrorAction SilentlyContinue).Trim()
    if ($saved -and (Test-Path -LiteralPath $saved)) {
        Set-Location -LiteralPath $saved
    }
}

# Expose the pwd file path globally so the prompt-wrapper at the bottom of
# this profile can access it after Starship has installed its own prompt.
$Global:__LastPwdFile = $LastPwdFile

# Save on graceful exit (covers `exit` / Ctrl+D).
$exitAction = [scriptblock]::Create(@"
    try {
        `$PWD.Path | Out-File -FilePath '$LastPwdFile' -Encoding utf8 -Force
    } catch {}
"@)
Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action $exitAction | Out-Null

# ===========================================================================
# Developer setup
# ===========================================================================

# --- PATH (per-session) ---------------------------------------------------
$wingetLinks = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links'
if (Test-Path $wingetLinks) { $env:PATH = "$wingetLinks;$env:PATH" }
$starshipBin = 'C:\Program Files\starship\bin'
if (Test-Path $starshipBin) { $env:PATH = "$starshipBin;$env:PATH" }
$gnuWin32 = 'C:\Program Files (x86)\GnuWin32\bin'
if (Test-Path $gnuWin32) { $env:PATH = "$gnuWin32;$env:PATH" }

# --- Editor ---------------------------------------------------------------
$env:EDITOR = 'code --wait'
$env:VISUAL = $env:EDITOR

# --- PSReadLine (better line editing) -------------------------------------
if (Get-Module -ListAvailable -Name PSReadLine) {
    Import-Module PSReadLine
    $psrlVersion = (Get-Module PSReadLine).Version
    Set-PSReadLineOption -EditMode Windows
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd
    Set-PSReadLineOption -HistoryNoDuplicates
    Set-PSReadLineOption -MaximumHistoryCount 50000
    # PredictionSource requires PSReadLine 2.1+ (default in PS7; PS5.1 ships 2.0)
    if ($psrlVersion -ge [version]'2.1.0') {
        Set-PSReadLineOption -PredictionSource History
    }
    if ($psrlVersion -ge [version]'2.2.0') {
        Set-PSReadLineOption -PredictionViewStyle ListView
    }
    Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Tab       -Function MenuComplete
    Set-PSReadLineKeyHandler -Key Ctrl+d    -Function DeleteCharOrExit
}

# --- Aliases (functions, since PS aliases can't take args) ----------------
function g    { git $args }
function gs   { git status -sb $args }
function ga   { git add $args }
function gaa  { git add -A $args }
function gc   { git commit -v $args }
function gcm  { param([Parameter(Mandatory=$true)][string]$m) git commit -m $m }
function gco  { git checkout $args }
function gcb  { git checkout -b $args }
function gb   { git branch $args }
function gd   { git diff $args }
function gds  { git diff --staged $args }
function gl   { git log --oneline --graph --decorate -20 $args }
function gll  { git log --oneline --graph --decorate --all $args }
function gp   { git push $args }
function gpl  { git pull --rebase --autostash $args }
function gf   { git fetch --all --prune $args }
if (Get-Command lazygit -ErrorAction SilentlyContinue) {
    function lg { lazygit $args }
}

function ll { eza -l --group-directories-first --icons=auto --git $args }
function la { eza -la --group-directories-first --icons=auto --git $args }
function lt { eza --tree --level=2 --icons=auto --group-directories-first $args }
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Set-Alias -Name ls -Value eza -Option AllScope -Force
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
    Set-Alias -Name cat -Value bat -Option AllScope -Force
}

function which { param([string]$cmd) (Get-Command $cmd -ErrorAction SilentlyContinue).Source }
function mkcd  { param([string]$p) New-Item -ItemType Directory -Path $p -Force | Out-Null; Set-Location $p }
function reload { . $PROFILE }
function path { $env:PATH -split ';' }

# Docker
if (Get-Command docker -ErrorAction SilentlyContinue) {
    function d   { docker $args }
    function dc  { docker compose $args }
    function dps { docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" }
}

# npm
function ni  { npm install $args }
function nr  { npm run $args }
function nrd { npm run dev $args }
function nrb { npm run build $args }
function nt  { npm test $args }

# --- zoxide ---------------------------------------------------------------
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- Starship prompt ------------------------------------------------------
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}

# --- Persist pwd: wrap whichever prompt is currently installed ------------
# Must run AFTER Starship (or any other prompt module), so we capture the
# final prompt function and wrap it.
$Global:__InnerPrompt = $function:prompt
function prompt {
    try { $PWD.Path | Out-File -FilePath $Global:__LastPwdFile -Encoding utf8 -Force } catch {}
    if ($Global:__InnerPrompt) { & $Global:__InnerPrompt } else { "PS $($PWD.Path)> " }
}

