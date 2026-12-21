# XCOM Mac Fix 0.7.0 — Finder preview

The Finder app puts setup, Windows Steam and **Play Enemy Within** in one
window. The Play button reuses an existing sign-in when Steam is already
open. Both the Finder app and the ZIP installer preserve your installed
XCOM Mac Fix v0.6.0 Steam library and saves. The FPS box and CSV remain opt-in.

**Requirements** — Apple Silicon, macOS 27 or later and a Steam copy of XCOM:
Enemy Unknown with Enemy Within. Allow about 25 GB free for the game and runtime.
For older macOS, the [v0.5.2 Rosetta prerelease](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.5.2)
remains available as a separate download.

**Finder preview DMG** — Drag **XCOM Mac Fix** to **Applications**. On a
fresh setup, click **Install**, then **Open Steam** to sign in and install
the game. The DMG and app use Developer ID signatures, and the DMG includes
Apple’s notarization ticket.

**ZIP installer** — Extract the ZIP and run `./install.sh` from its
`installer` folder. This updates the v0.6.0 Desktop launcher in place. On a
fresh setup, open the Desktop launcher and install the game through Steam.
[Installation and checksums](https://github.com/Hlbkomer/xcom-mac-fix/blob/main/installer/README.md).

**Tested** — The Finder preview launched the existing Steam copy from a
closed Steam client. Metal initialized, the game exited with code 0, and Steam
Cloud synced. The same Mach9 v0.8.1 and mtld3d v0.19.1 runtime recorded
**100.9 FPS median and 102.2 FPS average** in the
Meld tutorial on an M1 Max running macOS 27.3. The game ran at 1728×1117
fullscreen with High graphics, in-game VSync off, a 120 Hz display and the
default Apple adapter. The capture spans 4 minutes 40 seconds after skipping
the first minute. [Validation details](https://github.com/Hlbkomer/xcom-mac-fix/blob/main/release/VALIDATION.md).

Thanks to athei and the Mach9, Wine, FEX, Wine Mono and mtld3d contributors.
The upstream stride fix landed in [mtld3d #1063](https://github.com/athei/mtld3d/pull/1063).
