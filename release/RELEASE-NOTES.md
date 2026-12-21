# XCOM Mac Fix 0.6.0 — Mach9 prerelease

XCOM: Enemy Within now runs on Mach9's ARM64 Wine engine and its bundled
mtld3d v0.19.1. The installer drops Rosetta, x87sidecar and our custom D3D9 DLL
rebuild. The fix for fog and movement overlays comes from upstream mtld3d.
The installer sets up Wine Mono and Windows Steam in a new prefix.

**Requirements** — Apple Silicon, macOS 27 or later and a Steam copy of XCOM:
Enemy Unknown with Enemy Within. Allow about 25 GB free for the game and runtime.
For older macOS, the [v0.5.2 Rosetta prerelease](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.5.2)
remains available as a separate download.

**Install** — Verify the zip checksum, extract it, then run `./install.sh` in
`installer/`. Open **XCOM Enemy Within (Mach9).command**, sign in to Windows
Steam, and install the game in the default library. Open the shortcut again to
play. Launch with `--hud` to show FPS and write a session CSV, or `--fps` for
CSV only. Existing installations and local saves can be kept as a fallback.

**Tested** — M1 Max on macOS 27.3 with the default Apple adapter. At
1728×1117 fullscreen on a 60 Hz display with in-game VSync enabled, a normal
play session recorded **59.9 FPS median and 55.3 FPS average** across
23 minutes and 15 seconds of samples after the first minute. The session included tactical missions,
headquarters and loading, and ended cleanly.

A separate one-minute, same-save comparison at 1312×848 windowed recorded
**106.1 FPS median on Mach9 versus 51.6 on the prior Wine/Metal setup**. That
comparison measures both complete setups in one tactical scene. Broader
hardware and campaign coverage are pending.

Thanks to athei and the Mach9, Wine, FEX, Wine Mono and mtld3d contributors.
The upstream stride fix landed in [mtld3d #1063](https://github.com/athei/mtld3d/pull/1063).
