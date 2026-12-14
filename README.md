# GMod Velocity — Optimized Garry's Mod Client

**GMod Velocity** is an optimized standalone Garry's Mod client engineered for maximum FPS, instant startup, low RAM usage, and a modern customizable Dark-Glass UI — while keeping your original Steam installation **100% untouched** and remaining **100% VAC-safe** (zero DLL injection, zero binary patching).

## Highlights

- **Extreme FPS & Low Latency (1,000+ FPS capable)**
  - Optimized Source Engine DX9 & multicore pipeline (`-threads 2`, `mat_queue_mode 2`, `r_occlusion 1`, `r_fastzreject 0`, frame-sync bypass, P-core affinity & Chromium E-core isolation, 0.5 ms kernel timer).
  - Ultra-fast LuaJIT array-indexed hook dispatcher (`hook.lua`), cached `matproxy` (`SkyPaint`, `PlayerWeaponColor`, `PlayerColor`), and on-demand HUD/menu hooks.
- **Fast Boot, Fast Map Load & Low Memory**
  - Launches to main menu in ~2 seconds with automatic junk/cache cleanup and lossless WOF LZX compression for newly downloaded Workshop `.gma` addons.
  - Gentle memory governor keeps RAM usage low without in-game page-fault stutters.
- **Modern Customizable Dark-Glass UI**
  - Sleek redesigned Main Menu, SpawnMenu (`Q`), Context Menu (`C`), and Tool Panel with 12 built-in themes + custom HSL color picker.
  - Built-in **Optimization** panel inside *Customize UI* with 9 individual toggles (all enabled by default) + master **Custom UI** toggle.
  - Native Garry's Mod HUD (health, ammo, weapon selector) and native display mode preserved.
  - Multi-language support (FR, EN, ES, DE, RU, PT, IT, PL, TR) synced with your Garry's Mod language.
- **Standalone & Persistent**
  - Installed into its own folder (customizable destination) via **VelocityLoader** using zero-copy NTFS junctions — your Steam Garry's Mod is never modified.
  - Optional *"Import addons from GMod"* toggle + automatic persistent Vault for Velocity-installed addons.
  - All user settings (themes, optimization toggles, UI mode, `config.cfg`, `cl.db`) are saved in `%APPDATA%\GModVelocity\` and automatically restored across restarts and reinstalls.

## Installation

1. Make sure **Steam** is running and **Garry's Mod** is installed.
2. Download **`VelocityLoader.exe`** from the [Latest Release](https://github.com/valentinochevret/GModVelocity/releases/latest).
3. Run `VelocityLoader.exe`:
   - Your Garry's Mod installation is detected automatically (or click **Browse** to choose it).
   - Choose where to install **GMod Velocity** (default: `<Drive>:\VelocityGMod`).
   - Optionally enable **Import addons from GMod**.
   - Click **INSTALL** — the loader fetches the latest GMod Velocity files directly from this repository and creates a **Gmod Velocity** Desktop shortcut.

## Updating the Repository (Maintainers)

1. Update any client files inside this repository.
2. Regenerate `manifest.json` with the new version:
   ```powershell
   .\generate_manifest.ps1 -Version "2.6.1"
   ```
3. Commit and push to `main`. `VelocityLoader.exe` automatically fetches `manifest.json` and the latest files from `main`.
