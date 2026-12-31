#!/bin/bash
# Removes only AnyDock's own program files. It never deletes your apps, your files or other programs.
# For those it shows you the commands, and you decide.
set -u
[ "$(id -u)" != 0 ] || { echo "Please run it as your normal user, not as root."; exit 1; }
L=/usr/local/lib/anydock; S=/var/lib/anydock
echo "This removes the AnyDock program. Your files, your installed apps and the Windows box stay on the disk."
read -rp "Go on? [y/N] " r; [[ "$r" =~ ^[Yy] ]] || exit 0
if [ -f /etc/systemd/system/anydock-windows.service ]; then sudo systemctl stop anydock-windows.service; sudo rm -f /etc/systemd/system/anydock-windows.service; sudo systemctl daemon-reload; fi
sudo rm -f /etc/polkit-1/rules.d/49-anydock.rules /usr/local/bin/anydock
sudo rm -f $L/store.json $L/compose.yml $L/.env $L/oem/{setup.ps1,apps.ps1,office.ps1,install.bat,office.cmd,open.cmd,hidden.vbs}
sudo rmdir $L/oem $L 2>/dev/null
rm -f "$HOME/.local/share/applications/anydock.desktop" "$HOME/.local/share/applications/anydock-open.desktop"
cat <<T

AnyDock is removed. These things are still there. Only run a line if you are sure, there is no undo:

  Shared folder with your files:       $HOME/AnyDock
  Small Windows apps and their data:   rm -r ~/.local/share/anydock
  AnyDock settings:                    rm -r ~/.config/anydock
  The Windows box with everything in it (needs a lot of space):
                                       sudo docker rm anydock-windows
                                       sudo rm -r $S/windows
T
[ -s $S/packages.txt ] && { echo "  Programs that came with AnyDock. Keep the ones you use for something else:"; echo "    $(sort -u $S/packages.txt | tr '\n' ' ')"; }
exit 0
