' =====================================================================
'  Start-NoGlitch.vbs
'  Double-click to open Typeless WITHOUT the black-square glitch.
'  Made in Italy
' =====================================================================
Dim shell, scriptDir, ps1
Set shell = CreateObject("WScript.Shell")
scriptDir = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\"))
ps1 = scriptDir & "Start-TypelessNoGlitch.ps1"
shell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """ -Quiet", 0, False
