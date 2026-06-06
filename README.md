# Warband Linux WSE Installer

A Linux installer for running **Mount & Blade: Warband** with **Warband Script Extender (WSE)**.

This setup was built and tested for a Steam Warband installation on Linux. It installs a clean Warband copy, applies a Wine/Proton-friendly WSE build, creates launchers for Native and Diplomacy, and keeps Wine fallback launchers available.

## What This Installer Does

- Copies your Steam Warband installation into a separate install directory.
- Installs a working **WSE v4.7.0-compatible** build.
- Replaces `mb_warband.exe` with the included Warband 1.174-compatible executable from the WSE source repository.
- Creates a fresh 32-bit Wine prefix at `~/.wine_warband`.
- Installs the required DirectX 9 components with `winetricks`.
- Generates GE-Proton9-1 launchers by default.
- Also generates Wine fallback launchers.
- Backs up an existing Diplomacy module before reinstalling and restores it afterward.
- Backs up an existing Warband Wine registry key block when available and restores it into the fresh prefix.

## Why This Uses WSE v4.7.0

Newer WSE builds, especially the previously tested `v4.9.5`, may freeze on Linux/Wine/Proton after starting a new game at the `Launching Game` stage.

The working setup uses:

```text
WSE v4.7.0 by cmpxchg8b, K700
Build date: Nov 22 2018 17:55:51
WSE netcode version: 9
```

The WSE files are pulled from:

```text
https://github.com/Mr-Blondie/WSE-for-Warband
```

## Requirements

- Linux
- Steam version of Mount & Blade: Warband
- `git`
- `wine`
- `winetricks`
- `GE-Proton9-1` installed under:

```text
~/.steam/debian-installation/compatibilitytools.d/GE-Proton9-1/proton
```

Default Steam Warband path expected by the script:

```text
~/.steam/debian-installation/steamapps/common/MountBlade Warband
```

## Important Warning

The installer recreates these paths:

```text
~/Games/MountBlade Warband
~/.wine_warband
```

If the configured module already exists, it is backed up first and restored after reinstall. The backup path is printed at the end of installation.

## Installation

Clone this repository:

```bash
git clone https://github.com/asugan/warband-linux-wse.git
cd warband-linux-wse
```

Run the installer:

```bash
./install.sh
```

The script will ask for confirmation before wiping and rebuilding the install directory and Wine prefix.

## Custom Paths

Use a custom Warband source path:

```bash
./install.sh --path "/path/to/MountBlade Warband"
```

Use a custom install location:

```bash
./install.sh --location "$HOME/Games/MountBlade Warband"
```

Use a custom module name:

```bash
./install.sh --module "Diplomacy 4.litdum Reloaded!"
```

You can combine them:

```bash
./install.sh \
  --path "$HOME/.steam/debian-installation/steamapps/common/MountBlade Warband" \
  --location "$HOME/Games/MountBlade Warband" \
  --module "Diplomacy 4.litdum Reloaded!"
```

## Launchers

The installer generates these launchers in the repository directory.

### GE-Proton9-1 Launchers

Native:

```bash
./wse_warband
```

Diplomacy:

```bash
./wse_warband_diplomacy
```

### Wine Fallback Launchers

Native:

```bash
./wse_warband_wine
```

Diplomacy:

```bash
./wse_warband_diplomacy_wine
```

## Optional: Add Launchers to PATH

For convenient usage, copy the launchers into a directory on your `PATH`, for example:

```bash
cp ./wse_warband ~/.local/bin/
cp ./wse_warband_diplomacy ~/.local/bin/
cp ./wse_warband_wine ~/.local/bin/
cp ./wse_warband_diplomacy_wine ~/.local/bin/
```

Then run:

```bash
wse_warband_diplomacy
```

## Notes

- This repository does not vendor Warband or WSE binaries.
- WSE files are downloaded during installation from the configured public WSE repository.
- The default launcher uses GE-Proton9-1 because it performed better in testing.
- Wine fallback launchers are kept for troubleshooting.
- Steam itself does not need to contain WSE files; the installer works on a separate Warband copy under `~/Games`.

## License

The installer script keeps the original MIT license header from the upstream Linux WSE installer work it was derived from.
