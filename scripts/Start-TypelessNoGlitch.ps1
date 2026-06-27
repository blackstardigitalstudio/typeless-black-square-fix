# =====================================================================
#  Start-TypelessNoGlitch.ps1
#  Launches Typeless with GPU compositing disabled
#  (--disable-gpu-compositing), which is the root cause of the
#  "black square" overlay glitch. Closes any running instance first so
#  the flag actually takes effect (Typeless is single-instance).
#
#  Made in Italy
# =====================================================================

param([switch]$Quiet)
function Log($m){ if(-not $Quiet){ Write-Host $m } }

# Auto-detect the Typeless executable on this machine.
$exe = Join-Path $env:LOCALAPPDATA 'Programs\Typeless\Typeless.exe'
if (-not (Test-Path $exe)) {
    $p = (Get-Process Typeless -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1).Path
    if ($p) { $exe = $p }
}
if (-not (Test-Path $exe)) {
    Log "Typeless.exe not found. Is Typeless installed?"
    return
}

# Close current instances (single-instance lock would otherwise ignore the flag).
Get-Process Typeless -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 700

Start-Process -FilePath $exe -ArgumentList '--disable-gpu-compositing'
Log "Typeless started without the glitch (--disable-gpu-compositing)."
