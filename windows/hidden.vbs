' Runs one of AnyDock's own scripts without a black window.
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\OEM\" & WScript.Arguments(0), 0, True
