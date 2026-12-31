# Runs once at the end of the Windows setup. Lets Linux show single Windows apps. No keys, no activation.
$d='\\host.lan\Data\.anydock'; New-Item $d -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' fDenyTSConnections 0
$al='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server\TSAppAllowList'; New-Item $al -Force | Out-Null; Set-ItemProperty $al fDisabledAllowList 1 -Type DWord
$po='HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'; New-Item $po -Force | Out-Null; Set-ItemProperty $po fAllowUnlistedRemotePrograms 1 -Type DWord
Get-NetFirewallRule -Group '@FirewallAPI.dll,-28752' -ErrorAction SilentlyContinue | Enable-NetFirewallRule
$a=New-ScheduledTaskAction -Execute wscript.exe -Argument '//B C:\OEM\hidden.vbs apps.ps1'
$t=New-ScheduledTaskTrigger -AtLogOn
Register-ScheduledTask -TaskName AnyDockApps -Action $a -Trigger $t -RunLevel Limited -Force | Out-Null
$o=New-ScheduledTaskAction -Execute wscript.exe -Argument '//B C:\OEM\hidden.vbs office.ps1'
Register-ScheduledTask -TaskName AnyDockOffice -Action $o -Principal (New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest) -Force | Out-Null
# Windows allows one session at a time. Nobody may be signed in inside the box, or single windows are refused.
$wl='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
Set-ItemProperty $wl AutoAdminLogon '0'; Remove-ItemProperty $wl DefaultPassword -ErrorAction SilentlyContinue; Remove-ItemProperty $wl AutoLogonCount -ErrorAction SilentlyContinue
# A closed Windows desktop signs out after 2 minutes, so single windows work again.
Set-ItemProperty $po MaxDisconnectionTime 120000 -Type DWord
# Show "do you want to allow this app" as a normal window. The secure screen can't be shown on Linux.
Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' PromptOnSecureDesktop 0 -Type DWord
Get-Date -Format o | Set-Content "$d\ready.txt"
shutdown /r /t 5
