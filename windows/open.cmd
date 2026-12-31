@echo off
copy /y "\\host.lan\Data\%~1" "%USERPROFILE%\Downloads\" >nul
start "" /wait "%USERPROFILE%\Downloads\%~1"
