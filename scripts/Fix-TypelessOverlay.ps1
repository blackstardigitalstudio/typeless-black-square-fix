# =====================================================================
#  Fix-TypelessOverlay.ps1
#  Removes the stuck "black square" (the "Status" overlay window) that
#  Typeless sometimes leaves pinned on top of the screen because of a
#  transparent-window rendering glitch.
#
#  It hides that window WITHOUT closing Typeless. With -Restart it
#  restarts the whole app cleanly instead.
#
#  Usage:
#    powershell -ExecutionPolicy Bypass -File Fix-TypelessOverlay.ps1
#    powershell -ExecutionPolicy Bypass -File Fix-TypelessOverlay.ps1 -Restart
#
#  Made in Italy
# =====================================================================

param(
    [switch]$Restart,   # fully restart Typeless instead of just hiding the overlay
    [switch]$Quiet      # no console output (for silent launch from a shortcut)
)

function Log($msg) { if (-not $Quiet) { Write-Host $msg } }

$sig = @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public class TLWin {
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  public struct RECT { public int Left, Top, Right, Bottom; }
}
'@
if (-not ('TLWin' -as [type])) { Add-Type $sig }

$procs = Get-Process Typeless -ErrorAction SilentlyContinue
if (-not $procs) {
    Log "Typeless is not running: no black square to remove."
    return
}
$exePath = ($procs | Where-Object { $_.Path } | Select-Object -First 1).Path

# --- Restart mode -----------------------------------------------------
if ($Restart) {
    Log "Restarting Typeless..."
    $procs | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    if ($exePath -and (Test-Path $exePath)) {
        Start-Process $exePath '--disable-gpu-compositing'
        Log "Typeless restarted (without the glitch)."
    } else {
        Log "Executable not found: please restart Typeless manually."
    }
    return
}

# --- Default mode: hide the stuck overlay -----------------------------
$targetPids = $procs.Id
$hidden = New-Object System.Collections.ArrayList
$cb = [TLWin+EnumProc]{ param($h,$p)
    $wpid = 0; [TLWin]::GetWindowThreadProcessId($h, [ref]$wpid) | Out-Null
    if ($targetPids -contains $wpid -and [TLWin]::IsWindowVisible($h)) {
        $sb = New-Object System.Text.StringBuilder 256
        [TLWin]::GetWindowText($h, $sb, 256) | Out-Null
        $title = $sb.ToString()
        $r = New-Object TLWin+RECT; [TLWin]::GetWindowRect($h, [ref]$r) | Out-Null
        $w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
        # The stuck overlay is the visible window titled "Status".
        if ($title -eq 'Status') {
            [TLWin]::ShowWindow($h, 0) | Out-Null   # 0 = SW_HIDE
            [void]$hidden.Add("  - Hid window '$title' (${w}x${ht}) handle $h")
        }
    }
    return $true
}
[TLWin]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null

if ($hidden.Count -eq 0) {
    Log "No black square found (overlay 'Status' not visible). All good."
} else {
    Log "Black square removed:"
    $hidden | ForEach-Object { Log $_ }
}
