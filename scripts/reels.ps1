# Windows version of reels.sh: Instagram Reels in its own Chrome window at the right screen edge,
# only when Claude Desktop refused the mod the built-in browser.
# Usage: reels.ps1 open | close | pause | resume   (called by reels.sh under Git Bash)
param([string]$Action)

$Dir = Join-Path $env:USERPROFILE '.claude\reels'
$ChromeProfile = Join-Path $Dir 'chrome-profile'   # own profile so the Instagram login stays
$Paused = Join-Path $Dir 'paused'
$Root = Split-Path $PSScriptRoot -Parent
$Switch = Join-Path $Root 'switch'     # "off" = off (/reels off)
$Builtin = Join-Path $Root 'builtin'   # "open" = the mod opened the built-in browser
$Url = 'https://www.instagram.com/reels/'
$W = 500

New-Item -ItemType Directory -Force -Path $Dir | Out-Null

function Read-Flag($Path) { if (Test-Path $Path) { (Get-Content $Path -Raw).Trim() } else { '' } }

function Get-ReelsChrome {
  Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
    Where-Object { $_.CommandLine -and $_.CommandLine.Contains($ChromeProfile) }
}

function Close-Win { Get-ReelsChrome | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } }

function Open-Win {
  if ((Read-Flag $Builtin) -eq 'open' -or (Read-Flag $Switch) -eq 'off' -or (Get-ReelsChrome)) { return }
  Add-Type -AssemblyName System.Windows.Forms
  $Area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
  Start-Process chrome -ArgumentList @(
    "--user-data-dir=`"$ChromeProfile`"", "--app=$Url",
    "--window-size=$W,$($Area.Height)", "--window-position=$($Area.Right - $W),$($Area.Top)",
    '--no-first-run', '--no-default-browser-check'
  )
}

switch ($Action) {
  'open'   { Remove-Item $Paused -ErrorAction SilentlyContinue; Open-Win }
  'close'  { Remove-Item $Paused -ErrorAction SilentlyContinue; Close-Win }
  'pause'  { if (Get-ReelsChrome) { New-Item -ItemType File -Force -Path $Paused | Out-Null }; Close-Win }   # Claude waits for you
  'resume' { if (Test-Path $Paused) { Remove-Item $Paused; Open-Win } }
}
exit 0
