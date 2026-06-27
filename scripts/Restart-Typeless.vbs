' =====================================================================
'  Restart-Typeless.vbs
'  Double-click to fully close and reopen Typeless cleanly.
'  Made in Italy
' =====================================================================
Dim shell, scriptDir, ps1
Set shell = CreateObject("WScript.Shell")
scriptDir = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\"))
ps1 = scriptDir & "Fix-TypelessOverlay.ps1"
shell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """ -Restart -Quiet", 0, False
