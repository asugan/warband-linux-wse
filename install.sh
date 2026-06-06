#!/bin/bash

#MIT License
#
#Copyright (c) 2022 Rawley Fowler
#
#Permission is hereby granted, free of charge, to any person obtaining a copy
#of this software and associated documentation files (the "Software"), to deal
#in the Software without restriction, including without limitation the rights
#to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#copies of the Software, and to permit persons to whom the Software is
#furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all
#copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
#IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
#FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
#AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
#LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
#OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
#SOFTWARE.

set -e

function usage() {
	echo "
INSTALL WARBAND SCRIPT EXTENDER ON LINUX

./install.sh [-p PATH_TO_WARBAND] [-l INSTALL_LOC] [-m MODULE_NAME]

Installs Warband Script Extender on Linux using GE-Proton9-1 by default.
Wine fallback launchers are also generated.

If you don't specify PATH_TO_WARBAND, then we look in
'$HOME/.steam/debian-installation/steamapps/common/MountBlade\ Warband/'

If you don't specify INSTALL_LOC then we install in
'$HOME/Games/MountBlade\ Warband'

Requirements to run:
- git
- Wine
- Winetricks
- GE-Proton9-1 under Steam compatibilitytools.d
"
	exit 1
}

PATH_TO_WARBAND="$HOME/.steam/debian-installation/steamapps/common/MountBlade Warband"
INSTALL_LOC="$HOME/Games/MountBlade Warband"
MODULE_NAME="Diplomacy 4.litdum Reloaded!"
WINE_PREFIX="$HOME/.wine_warband"
STEAM_ROOT="$HOME/.steam/debian-installation"
STEAM_COMPAT_PREFIX="$STEAM_ROOT/steamapps/compatdata/48700"
PROTON_BIN="$STEAM_ROOT/compatibilitytools.d/GE-Proton9-1/proton"

while [[ "$#" -gt 0 ]]; do
    case $1 in
        -p|--path) PATH_TO_WARBAND="$2"; shift ;;
        -l|--location) INSTALL_LOC="$2"; shift ;;
        -m|--module) MODULE_NAME="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

WSE_REPO="https://github.com/Mr-Blondie/WSE-for-Warband"

[ ! -x "$(command -v git)" ] && echo "You are missing git, please install it." && exit 1
[ ! -x "$(command -v wine)" ] && echo "You are missing wine, please install it. and follow the README to setup the correct prefix." && exit 1
[ ! -x "$(command -v winetricks)" ] && echo "You are missing winetricks, please install it." && exit 1
[ ! -d "$PATH_TO_WARBAND" ] && echo "Warband path does not exist: $PATH_TO_WARBAND" && exit 1
[ ! -x "$PROTON_BIN" ] && echo "GE-Proton9-1 was not found at: $PROTON_BIN" && exit 1

echo "Installing WSE + Warband to: $INSTALL_LOC"
echo "Sourcing Warband from $PATH_TO_WARBAND"
echo "Using WSE v4.7.0-compatible build from: $WSE_REPO"
echo "Using GE-Proton9-1 from: $PROTON_BIN"
echo
echo "The following directories will be wiped to install warband: "
echo " $INSTALL_LOC  $WINE_PREFIX"
echo
echo "If an existing '$MODULE_NAME' module is found, it will be backed up and restored."
read -p "Are you sure you want to continue? [YyNn]: " -n 1 -r
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
	echo
	echo "Stopping installation."
	exit 0
fi

echo
BACKUP_ROOT="$HOME/Games/warband_wse_script_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_ROOT"

if [ -d "$INSTALL_LOC/Modules/$MODULE_NAME" ]; then
	echo "Backing up module: $MODULE_NAME"
	mkdir -p "$BACKUP_ROOT/Modules"
	cp -a "$INSTALL_LOC/Modules/$MODULE_NAME" "$BACKUP_ROOT/Modules/"
fi

if [ -f "$WINE_PREFIX/user.reg" ]; then
	cp -a "$WINE_PREFIX/user.reg" "$BACKUP_ROOT/user.reg.before-clean"
fi

echo "Creating custom run script."
echo "#!/bin/sh
cd \"$INSTALL_LOC\" || exit 1
export STEAM_COMPAT_CLIENT_INSTALL_PATH=\"\$HOME/.steam/debian-installation\"
export STEAM_COMPAT_DATA_PATH=\"\$HOME/.steam/debian-installation/steamapps/compatdata/48700\"
export SteamAppId=48700
export SteamGameId=48700
export PROTON_NO_FSYNC=1
export PROTON_NO_ESYNC=1
export WINEDEBUG=-all
export WINEDLLOVERRIDES=\"winegstreamer=d;dxdiagn=d;devenum=d;msvfw32=d\"
exec \"\$HOME/.steam/debian-installation/compatibilitytools.d/GE-Proton9-1/proton\" run \"$INSTALL_LOC/WSELoader.exe\"
" > wse_warband
chmod +x wse_warband

echo "#!/bin/sh
cd \"$INSTALL_LOC\" || exit 1
export STEAM_COMPAT_CLIENT_INSTALL_PATH=\"\$HOME/.steam/debian-installation\"
export STEAM_COMPAT_DATA_PATH=\"\$HOME/.steam/debian-installation/steamapps/compatdata/48700\"
export SteamAppId=48700
export SteamGameId=48700
export PROTON_NO_FSYNC=1
export PROTON_NO_ESYNC=1
export WINEDEBUG=-all
export WINEDLLOVERRIDES=\"winegstreamer=d;dxdiagn=d;devenum=d;msvfw32=d\"
exec \"\$HOME/.steam/debian-installation/compatibilitytools.d/GE-Proton9-1/proton\" run \"$INSTALL_LOC/WSELoader.exe\" --module \"$MODULE_NAME\"
" > wse_warband_diplomacy
chmod +x wse_warband_diplomacy

echo "#!/bin/sh
cd \"$INSTALL_LOC\" || exit 1
export WINEPREFIX=\"\$HOME/.wine_warband\"
export WINEARCH=win32
export WINEDEBUG=-all
export WINEDLLOVERRIDES=\"winegstreamer=d;dxdiagn=d;devenum=d;msvfw32=d\"
exec wine \"$INSTALL_LOC/WSELoader.exe\"
" > wse_warband_wine
chmod +x wse_warband_wine

echo "#!/bin/sh
cd \"$INSTALL_LOC\" || exit 1
export WINEPREFIX=\"\$HOME/.wine_warband\"
export WINEARCH=win32
export WINEDEBUG=-all
export WINEDLLOVERRIDES=\"winegstreamer=d;dxdiagn=d;devenum=d;msvfw32=d\"
exec wine \"$INSTALL_LOC/WSELoader.exe\" --module \"$MODULE_NAME\"
" > wse_warband_diplomacy_wine
chmod +x wse_warband_diplomacy_wine

echo
rm -rf -- "$INSTALL_LOC" "$WINE_PREFIX"
mkdir -p "$INSTALL_LOC"
cd "$INSTALL_LOC"

echo "Creating a copy of Warband to perform the installation upon."
cp -a "$PATH_TO_WARBAND"/. .

echo "Downloading working WSE build."
TMP_WSE="$(mktemp -d)"
git clone --depth 1 "$WSE_REPO" "$TMP_WSE"

echo "Installing WSE v4.7.0-compatible files."
cp -a "$TMP_WSE/WSELoader.exe" \
	"$TMP_WSE/WSELoaderServer.exe" \
	"$TMP_WSE/WSELib.dll" \
	"$TMP_WSE/WSELibNoSSE.dll" \
	"$TMP_WSE/WSELibDedicated.dll" \
	"$TMP_WSE/wse_settings.ini" \
	"$TMP_WSE/lua51.dll" \
	"$TMP_WSE/msvcp120.dll" \
	"$TMP_WSE/msvcr120.dll" \
	"$INSTALL_LOC/"
cp -a "$TMP_WSE/mb_warband_old.exe" "$INSTALL_LOC/mb_warband.exe"

if [ -d "$BACKUP_ROOT/Modules/$MODULE_NAME" ]; then
	echo "Restoring module: $MODULE_NAME"
	rm -rf "$INSTALL_LOC/Modules/$MODULE_NAME"
	cp -a "$BACKUP_ROOT/Modules/$MODULE_NAME" "$INSTALL_LOC/Modules/"
fi

echo "Setting up wine"
WINEARCH="win32" WINEPREFIX="$WINE_PREFIX" wineboot -u >/dev/null 2>&1 || true
WINEARCH="win32" WINEPREFIX="$WINE_PREFIX" winetricks -q d3dx9 d3dx9_42
WINEARCH="win32" WINEPREFIX="$WINE_PREFIX" wine reg add "HKEY_CURRENT_USER\Software\Wine\Direct3D" /v MaxShaderModelVS /t REG_DWORD /d 0 /f >/dev/null 2>&1 || true
WINEARCH="win32" WINEPREFIX="$WINE_PREFIX" wine reg add "HKEY_CURRENT_USER\Software\Wine\Direct3D" /v MaxShaderModelPS /t REG_DWORD /d 0 /f >/dev/null 2>&1 || true

if [ -f "$BACKUP_ROOT/user.reg.before-clean" ]; then
	echo "Restoring Warband registry keys."
	python3 - "$BACKUP_ROOT/user.reg.before-clean" "$WINE_PREFIX/user.reg" <<'PY'
import pathlib
import sys

src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(sys.argv[2])
lines = src.read_text(errors="ignore").splitlines()
sections = []
i = 0
while i < len(lines):
    line = lines[i]
    low = line.lower()
    if low.startswith("[software\\\\mountandbladewarbandkeys]") or low.startswith("[software\\\\mountandbladewarbandkeys\\"):
        block = [line]
        i += 1
        while i < len(lines) and not lines[i].startswith("["):
            block.append(lines[i])
            i += 1
        sections.append("\n".join(block).rstrip())
        continue
    i += 1

if sections:
    out = dst.read_text(errors="ignore") if dst.exists() else "WINE REGISTRY Version 2\n"
    out_lines = out.splitlines()
    new = []
    i = 0
    while i < len(out_lines):
        low = out_lines[i].lower()
        if low.startswith("[software\\\\mountandbladewarbandkeys]") or low.startswith("[software\\\\mountandbladewarbandkeys\\"):
            i += 1
            while i < len(out_lines) and not out_lines[i].startswith("["):
                i += 1
            continue
        new.append(out_lines[i])
        i += 1
    dst.write_text("\n".join(new).rstrip() + "\n\n" + "\n\n".join(sections) + "\n", errors="ignore")
PY
fi

echo "Cleaning up."
rm -rf "$TMP_WSE"
echo "$BACKUP_ROOT" > "$INSTALL_LOC/.script_install_backup_path"

GREEN='\033[0;32m'
NC='\033[0m'

printf "
${GREEN}Installation complete!${NC} Happy modding!\n
\n
Warband with WSE has been installed to: $INSTALL_LOC\n
Backup path: $BACKUP_ROOT\n
\n
If you want to add this to your path, copy 'wse_warband' or 'wse_warband_diplomacy' at the root of this project\n
to somewhere on your path to make it easily runnable.\n
\n
Ex: chmod +x ./wse_warband && sudo cp ./wse_warband /usr/bin/warband\n
\n
Then simply run in a terminal or via dmenu/rofi with 'warband'.\n
\n
Run Native WSE:\n
   ./wse_warband\n
\n
Run Diplomacy WSE:\n
   ./wse_warband_diplomacy\n
\n
Wine fallback launchers:\n
   ./wse_warband_wine\n
   ./wse_warband_diplomacy_wine\n
"
