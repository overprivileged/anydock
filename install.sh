#!/bin/bash
# AnyDock 0.1 EXPERIMENTAL installer for Ubuntu 26.04. Read it before you run it.
#   bash install.sh             asks first, then installs
#   bash install.sh --no-windows   without the real Windows box (no Office, but no big download)
#   bash install.sh --pro       Windows 11 Pro (your own licence) instead of Microsoft's 90 day trial
set -euo pipefail
WIN=1; ED=11e; YES=0
for a in "$@"; do case "$a" in --no-windows) WIN=0;; --pro) ED=11;; --yes) YES=1;; *) echo "unknown: $a"; exit 1;; esac; done
D="$(cd "$(dirname "$0")" && pwd)"; L=/usr/local/lib/anydock; S=/var/lib/anydock; ME=$(id -un)
stop(){ echo "Sorry: $1"; exit 1; }
[ "$(id -u)" != 0 ] || stop "please run it as your normal user, not as root."
. /etc/os-release; [ "$ID $VERSION_ID" = "ubuntu 26.04" ] || stop "this version only knows Ubuntu 26.04. You have $PRETTY_NAME."
[ "$(uname -m)" = x86_64 ] || stop "this needs a 64-bit Intel or AMD computer."
FREE=$(df --output=avail -BG / | tail -1 | tr -dc 0-9); MEM=$(awk '/MemTotal/{print int($2/1048576)}' /proc/meminfo)
if [ $WIN = 1 ] && { [ ! -e /dev/kvm ] || [ "$FREE" -lt 60 ] || [ "$MEM" -lt 7 ]; }; then echo "No Windows box on this computer: it needs virtualization switched on, 60 GB free disk (you have $FREE) and 8 GB memory (you have $MEM). Installing the rest."; WIN=0; fi
[[ "$HOME" =~ ^/[A-Za-z0-9._/-]+$ ]] || stop "your home folder has unusual letters in its name."
cat <<T

AnyDock will do this, with your admin password:
 1. Install Wine, FreeRDP and bubblewrap from Ubuntu
 2. Add the official Waydroid list (repo.waydro.id) and download Android, about 1 GB
$([ $WIN = 1 ] && echo " 3. Install Docker and prepare a real Windows box. Windows (about 7 GB) downloads when you first need it.
    You accept Microsoft's terms for it, and you need your own licence.")
 It makes one folder, $HOME/AnyDock. Only that folder is shared with Windows apps.

T
[ $YES = 1 ] || { read -rp "Go on? [y/N] " r; [[ "$r" =~ ^[Yy] ]] || exit 0; }
export DEBIAN_FRONTEND=noninteractive; T0=$(date +%s)
sudo mkdir -p $L $S; sudo touch $S/packages.txt
add(){ local p n=(); for p in "$@"; do dpkg -s "$p" >/dev/null 2>&1 || n+=("$p"); done; [ ${#n[@]} = 0 ] && return 0
 sudo -E apt-get -o DPkg::Lock::Timeout=300 install -y -qq "${n[@]}" >/dev/null; printf '%s\n' "${n[@]}" | sudo tee -a $S/packages.txt >/dev/null; }

echo "1. Windows apps (Wine)"; sudo apt-get -o DPkg::Lock::Timeout=300 update -qq
add wine bubblewrap freerdp3-x11 curl ca-certificates zenity python3-gi gir1.2-gtk-4.0 gir1.2-adw-1 desktop-file-utils xdg-utils

echo "2. Android apps (Waydroid)"
if ! command -v waydroid >/dev/null; then t=$(mktemp); curl -fsSL https://repo.waydro.id -o "$t"; sudo bash "$t" >/dev/null; rm -f "$t"; sudo apt-get update -qq; add waydroid; fi
[ -f /var/lib/waydroid/images/system.img ] || { sudo waydroid init -s VANILLA >/dev/null; sudo touch $S/android-by-anydock; }
sudo systemctl enable -q --now waydroid-container || true

echo "3. AnyDock"
sudo install -m 755 "$D/anydock" /usr/local/bin/anydock; sudo install -m 644 "$D/store.json" $L/store.json
mkdir -p "$HOME/AnyDock/.anydock" "$HOME/.config/anydock" "$HOME/.local/share/applications"; chmod 700 "$HOME/.config/anydock"
cat > "$HOME/.local/share/applications/anydock.desktop" <<T
[Desktop Entry]
Type=Application
Name=AnyDock
Comment=Open Windows and Android apps
Exec=/usr/local/bin/anydock gui
Icon=application-x-executable
Categories=Utility;
T
cat > "$HOME/.local/share/applications/anydock-open.desktop" <<T
[Desktop Entry]
Type=Application
Name=Open with AnyDock
Exec=/usr/local/bin/anydock open %f
Icon=application-x-executable
NoDisplay=true
MimeType=application/x-ms-dos-executable;application/vnd.microsoft.portable-executable;application/x-msdownload;application/x-msi;application/vnd.android.package-archive;
T
update-desktop-database "$HOME/.local/share/applications"
for m in application/x-ms-dos-executable application/vnd.microsoft.portable-executable application/x-msdownload application/x-msi application/vnd.android.package-archive; do xdg-mime default anydock-open.desktop $m 2>/dev/null || true; done

if [ $WIN = 1 ]; then echo "4. Real Windows box (Docker)"
 add docker.io docker-compose-v2; sudo systemctl enable -q --now docker
 P="$HOME/.config/anydock/windows.pass"; [ -s "$P" ] || (umask 077; python3 -c 'import secrets,string; print("Aa1"+"".join(secrets.choice(string.ascii_letters+string.digits) for _ in range(20)))' > "$P")
 R=$((MEM/2)); [ $R -gt 10 ] && R=10; [ $R -lt 4 ] && R=4; C=$(($(nproc)*3/4)); [ $C -lt 2 ] && C=2
 sudo mkdir -p $L/oem $S/windows; sudo install -m 644 "$D"/windows/* $L/oem/
 printf 'WPASS=%s\n' "$(cat "$P")" | sudo sh -c "umask 077; cat > $L/.env"
 sudo tee $L/compose.yml >/dev/null <<T
name: anydock
services:
  windows:
    image: ghcr.io/dockur/windows:6.03
    container_name: anydock-windows
    environment:
      VERSION: "$ED"
      RAM_SIZE: "${R}G"
      CPU_CORES: "$C"
      DISK_SIZE: "64G"
      USERNAME: "any"
      PASSWORD: "\${WPASS}"
    devices: ["/dev/kvm", "/dev/net/tun"]
    cap_add: ["NET_ADMIN"]
    ports: ["127.0.0.1:47306:8006", "127.0.0.1:47389:3389/tcp"]
    volumes: ["$S/windows:/storage", "$L/oem:/oem", "$HOME/AnyDock:/shared"]
    restart: "no"
    stop_grace_period: 2m
T
 sudo tee /etc/systemd/system/anydock-windows.service >/dev/null <<T
[Unit]
Description=AnyDock Windows box
After=docker.service network-online.target
Requires=docker.service
[Service]
WorkingDirectory=$L
ExecStart=/usr/bin/docker compose up --no-color
ExecStop=/usr/bin/docker compose stop
TimeoutStopSec=180
T
 # You may start and stop only this one box. No docker group, because that is almost the same as full admin rights.
 sudo tee /etc/polkit-1/rules.d/49-anydock.rules >/dev/null <<T
polkit.addRule(function(a, s) {
  if (a.id == "org.freedesktop.systemd1.manage-units" && a.lookup("unit") == "anydock-windows.service" &&
      ["start", "stop"].indexOf(a.lookup("verb")) >= 0 && s.user == "$ME") return polkit.Result.YES;
});
T
 sudo systemctl daemon-reload
fi
echo; echo "Please restart your computer once before you open Android apps."; echo "Done in $(( ($(date +%s)-T0)/60 )) min. Open AnyDock from your app menu, or double-click an .exe or .apk."; anydock status
