# =====================================================================
#  Install.ps1  -  Typeless Black Square Fix
#
#  - Creates two Desktop shortcuts:
#       "Typeless (No Glitch)"  -> opens Typeless without the glitch
#       "Remove Black Square"   -> hides the stuck black square
#  - Optionally patches the Windows autostart entry so Typeless always
#    launches with the fix (with a local backup so it can be undone).
#
#  Usage:
#    powershell -ExecutionPolicy Bypass -File Install.ps1
#    powershell -ExecutionPolicy Bypass -File Install.ps1 -PatchAutostart
#    powershell -ExecutionPolicy Bypass -File Install.ps1 -NoAutostart
#
#  Made in Italy
# =====================================================================

param(
    [switch]$PatchAutostart,   # patch autostart without asking
    [switch]$NoAutostart       # skip autostart without asking
)

$root      = $PSScriptRoot
$scripts   = Join-Path $root 'scripts'
$desktop   = [Environment]::GetFolderPath('Desktop')
$wscript   = Join-Path $env:WINDIR 'System32\wscript.exe'
$typelessExe = Join-Path $env:LOCALAPPDATA 'Programs\Typeless\Typeless.exe'
$icon = if (Test-Path $typelessExe) { "$typelessExe,0" } else { $null }

function New-Shortcut($name, $vbs, $desc) {
    $ws = New-Object -ComObject WScript.Shell
    $lnk = $ws.CreateShortcut((Join-Path $desktop "$name.lnk"))
    $lnk.TargetPath = $wscript
    $lnk.Arguments = '"' + (Join-Path $scripts $vbs) + '"'
    $lnk.WorkingDirectory = $scripts
    if ($icon) { $lnk.IconLocation = $icon }
    $lnk.Description = $desc
    $lnk.Save()
    Write-Host "  + Desktop shortcut: $name"
}

Write-Host "Installing Typeless Black Square Fix..." -ForegroundColor Cyan
New-Shortcut 'Typeless (No Glitch)' 'Start-NoGlitch.vbs' 'Open Typeless without the black-square glitch'
New-Shortcut 'Remove Black Square'  'Hide-BlackSquare.vbs' 'Hide the stuck Typeless black square'

# --- Autostart patch --------------------------------------------------
$doPatch = $false
if ($PatchAutostart) { $doPatch = $true }
elseif ($NoAutostart) { $doPatch = $false }
else {
    $ans = Read-Host "`nAlso make the fix permanent at Windows startup? (recommended) [Y/n]"
    $doPatch = ($ans -eq '' -or $ans -match '^(y|yes|s|si)$')
}

if ($doPatch) {
    $key  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $name = 'Typeless.exe'
    $cur  = (Get-ItemProperty -Path $key -Name $name -ErrorAction SilentlyContinue).$name
    if (-not $cur) {
        Write-Host "  ! No Typeless autostart entry found - skipping (open it once so it registers, then re-run)." -ForegroundColor Yellow
    } elseif ($cur -like '*--disable-gpu-compositing*') {
        Write-Host "  = Autostart already patched."
    } else {
        # Save a backup so Uninstall.ps1 can restore the exact original value.
        Set-Content -Path (Join-Path $root 'autostart-backup.txt') -Value $cur -Encoding UTF8
        Set-ItemProperty -Path $key -Name $name -Value ($cur + ' --disable-gpu-compositing')
        Write-Host "  + Autostart patched (original value backed up to autostart-backup.txt)."
    }
} else {
    Write-Host "  - Autostart left unchanged. Use the 'Typeless (No Glitch)' shortcut to open it cleanly."
}

Write-Host "`nDone. Made in Italy." -ForegroundColor Green
