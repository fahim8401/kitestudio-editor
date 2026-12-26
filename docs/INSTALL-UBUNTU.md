# Install KiteStudio on Ubuntu

The first Linux desktop package targets Ubuntu 24.04 LTS (x86_64). Ubuntu 22.04 is a compatibility target and should be tested before relying on it. Other distributions may work but are not yet supported.

## Requirements

Install:
- Python 3.9 or newer
- Node.js 22 or newer, with npm
- FFmpeg (including ffprobe)
- Chromium or Google Chrome

KiteStudio does not install system packages or use sudo automatically. Install these prerequisites using trusted distribution or vendor instructions.

## Install the package

Download the `.deb` from the KiteStudio GitHub release page, then run:

```sh
sudo apt install ./kitestudio_VERSION_amd64.deb
```

Launch **KiteStudio** from the Applications menu, or run `kitestudio` in a terminal. The first launch installs the app's pinned JavaScript dependencies into its application directory, so the installation location must be writable during this first setup. For a system-wide read-only install, run `sudo npm ci --prefix /opt/kitestudio --no-audit --no-fund` once after installation.

## Run from source

```sh
sudo apt install python3 nodejs npm ffmpeg chromium-browser
git clone https://github.com/fahim8401/kitestudio-editor.git
cd kitestudio-editor
npm ci
./linux/kitestudio
```

If your Ubuntu release provides Chromium as a Snap, use the installed Chromium command or install Google Chrome instead. Node.js must be version 22 or newer; the version in the Ubuntu archive may be older.

## Data and logs

Settings and previews remain in `~/.kitestudio` (or the directory selected by `KITESTUDIO_HOME`). Launcher logs are written to `~/.local/state/kitestudio/server.log`.

## Troubleshooting

- **Chromium not found:** install Chromium or Google Chrome and ensure its executable is on PATH.
- **Node.js too old:** install Node.js 22 or newer.
- **Render fails:** check that both `ffmpeg` and `ffprobe` are on PATH.
- **Server won't start:** inspect `~/.local/state/kitestudio/server.log`.

The Linux launcher uses a dedicated Chromium profile and terminates the local KiteStudio server when its app window closes. It does not expose the server to the LAN.
