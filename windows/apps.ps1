# Tells AnyDock which apps are in the Start menu: only their names and paths.
$sh=New-Object -ComObject WScript.Shell
while($true){
  $l=@(Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs","$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter *.lnk -ErrorAction SilentlyContinue |
    ForEach-Object { $p=$sh.CreateShortcut($_.FullName).TargetPath; if($p -like '*.exe' -and $p -notlike "$env:windir\*" -and $_.BaseName -notmatch 'uninstall|help|readme|Telemetry|Language Preferences|Spreadsheet Compare|Database Compare|OneDrive|Media Player Legacy'){ [pscustomobject]@{name=$_.BaseName;path=$p} } } | Sort-Object name -Unique)
  try{ ConvertTo-Json -InputObject $l | Set-Content '\\host.lan\Data\.anydock\apps.json' -Encoding UTF8 }catch{}
  Start-Sleep 60 }
