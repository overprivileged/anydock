# AnyDock 0.1 (EXPERIMENTAL)

Open Windows and Android apps on your normal Ubuntu. Free and open source. You keep your Linux, there is no new system to install.

Built and fixed with the help of Claude (AI), tested on a real Ubuntu 26.04 machine in the cloud. AnyDock does not invent anything new. It connects free tools that other people made and picks the right one for each file.

| You open | It uses | Can it read your files? |
|---|---|---|
| small Windows app (.exe, .msi) | [Wine](https://www.winehq.org), locked away with [bubblewrap](https://github.com/containers/bubblewrap) | only the folder `~/AnyDock` |
| Office and other big Windows apps | a real Windows in a box ([dockur/windows](https://github.com/dockur/windows)), shown with [FreeRDP](https://www.freerdp.com) | only the folder `~/AnyDock` |
| Android app (.apk) | [Waydroid](https://waydro.id), each app in its own window | not tested yet, Waydroid keeps Android in its own box |

Check it yourself any time: `anydock check` writes a fake secret into your home folder and lets a Windows app try to read it.

## Install (Ubuntu 26.04, 64-bit Intel or AMD)
**Try it on a test computer or in a virtual machine first, and back up your files.** 
```bash
sudo apt install curl
curl -L https://github.com/overprivileged/anydock/archive/refs/heads/main.tar.gz | tar xz
cd anydock-main
less install.sh      # read what it does, press q to close
bash install.sh
```
**Restart your computer once after the install.** In one of our tests Android only started after that.

The real Windows box needs virtualization switched on, 8 GB memory and 60 GB free disk. Without that, everything else still installs.

## Good to know
- You need your own Windows and Office licence. By default the box uses Microsoft's 90 day trial of Windows 11 Enterprise. `--pro` uses Windows 11 Pro. AnyDock has no keys.
- The lock protects your files. It is not a perfect wall: a locked app can still use the internet and draw on your screen. Don't open files you don't trust.
- No Mac apps yet. Games with strict anti-cheat won't work.
- No tracking. AnyDock itself contacts: Ubuntu's servers, repo.waydro.id and Waydroid's image servers, ghcr.io, api.github.com and github.com, f-droid.org, officecdn.microsoft.com, oobesaas.adobe.com, and Microsoft's servers for Windows.

## What I tested (31 December 2026)
Ubuntu 26.04.1 on a cloud computer with 8 cores and **no graphics card**.

| Worked | Not tested |
|---|---|
| Install in 80 seconds (without the Windows download) | A real laptop or PC, graphics cards |
| 7-Zip from the store | Sound, printing, games |
| Wikipedia for Android in its own window | Android apps with a login |
| Word, Excel and PowerPoint open (Windows took 16 minutes, Office 4) | Typing, saving, signing in |
| Adobe's installer opens and asks for the sign-in | Photoshop itself |

A black Windows text window can open next to an installer. It does nothing bad, you can ignore it.

Something broke? Please open an issue with the text you see. Never post passwords or licence keys.

## Remove it
`bash uninstall.sh` removes only AnyDock's own program files. Your files, your apps and the Windows box stay, and it shows you the commands for them.

## Similar projects
[WinBoat](https://github.com/winboat-org/winboat), [WinPodX](https://github.com/kernalix7/winpodx), [WinApps](https://github.com/winapps-org/winapps) and LinOffice do the Windows part, with more features. The setup of remote app windows follows the same idea as theirs.

Not affiliated with Microsoft, Adobe, Google or any project named here.
