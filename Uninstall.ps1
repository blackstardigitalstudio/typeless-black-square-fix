# =====================================================================
#  Uninstall.ps1  -  Typeless Black Square Fix
#  Removes the Desktop shortcuts and restores the original autostart
#  entry (if it was patched).
#  Made in Italy
# =====================================================================

$root    = $PSScriptRoot
$desktop = [Environment]::GetFolderPath('Desktop')

foreach ($n in @('Typeless (No Glitch)', 'Remove Black Square')) {
    $p = Join-Path $desktop "$n.lnk"
    if (Test-Path $p) { Remove-Item $p -Force; Write-Host "  - Removed shortcut: $n" }
}

$key  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$name = 'Typeless.exe'
$backup = Join-Path $root 'autostart-backup.txt'
$cur = (Get-ItemProperty -Path $key -Name $name -ErrorAction SilentlyContinue).$name

if (Test-Path $backup) {
    $orig = (Get-Content $backup -Raw).Trim()
    Set-ItemProperty -Path $key -Name $name -Value $orig
    Remove-Item $backup -Force
    Write-Host "  - Autostart restored to its original value."
} elseif ($cur -like '*--disable-gpu-compositing*') {
    $restored = ($cur -replace '\s*--disable-gpu-compositing', '').Trim()
    Set-ItemProperty -Path $key -Name $name -Value $restored
    Write-Host "  - Removed the fix flag from autostart."
} else {
    Write-Host "  = Autostart was not patched, nothing to restore."
}

Write-Host "`nUninstalled. Made in Italy." -ForegroundColor Green
