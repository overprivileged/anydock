@echo off
title Office for AnyDock
del C:\OEM\office.done 2>nul
echo Getting Office from Microsoft. This can take 10 to 30 minutes.
echo You need your own Microsoft 365 licence.
schtasks /run /tn AnyDockOffice >nul
:w
timeout /t 5 /nobreak >nul
if not exist C:\OEM\office.done goto w
type C:\OEM\office.done
timeout /t 8 /nobreak >nul
