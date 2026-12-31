# Installs Word, Excel and PowerPoint from Microsoft's own server. You need your own licence.
Remove-Item C:\OEM\office.done -ErrorAction SilentlyContinue
Write-Host 'Getting Office from Microsoft. This can take 10 to 30 minutes.'
$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol='Tls12'
$o='C:\OEM\odt'; New-Item $o -ItemType Directory -Force | Out-Null
Invoke-WebRequest 'https://officecdn.microsoft.com/pr/wsus/setup.exe' -OutFile $o\setup.exe -UseBasicParsing
$g=Get-AuthenticodeSignature $o\setup.exe
if($g.Status -ne 'Valid' -or $g.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation'){ 'The file is not signed by Microsoft. Stopped.' | Set-Content C:\OEM\office.done; exit 1 }
@'
<Configuration><Add OfficeClientEdition="64" Channel="Current"><Product ID="O365ProPlusRetail"><Language ID="MatchOS" Fallback="en-us" />
<ExcludeApp ID="Access" /><ExcludeApp ID="Groove" /><ExcludeApp ID="Lync" /><ExcludeApp ID="OneDrive" /><ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" /><ExcludeApp ID="OutlookForWindows" /><ExcludeApp ID="Publisher" /><ExcludeApp ID="Teams" />
</Product></Add></Configuration>
'@ | Set-Content $o\c.xml -Encoding UTF8
Start-Process $o\setup.exe "/configure $o\c.xml" -Wait
if(Test-Path 'C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE'){ $m='Done. Word, Excel and PowerPoint are now in AnyDock.' } else { $m='Office is not installed.' }
$m | Set-Content C:\OEM\office.done
