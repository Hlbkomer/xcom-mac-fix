# XCOM Mac Fix

**[Download v0.7.0 — Mach9 prerelease](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.7.0)**

Play the Steam Windows version of **XCOM: Enemy Within** on Apple Silicon with
Mach9. Mach9 uses ARM64 Wine and FEX to run the original 32-bit game, and its
bundled mtld3d draws Direct3D 9 through Metal. The upstream renderer includes
the fix for XCOM's fog edges and movement highlights.

**v0.7.0 is a prerelease for Apple Silicon on macOS 27 or later.** You need a
Steam account that owns XCOM: Enemy Unknown and the Enemy Within expansion,
an internet connection and about 25 GB of free space. For older macOS, see the
[Rosetta v0.5.2 release](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.5.2).

## Install or update

The **Finder preview DMG** adds a Mac app with **Install**, **Open Steam** and
**Play Enemy Within**. Open the DMG and drag **XCOM Mac Fix** to **Applications**.
If you already installed the game with the Mach9 build, replace the old app and
click **Play Enemy Within**. The app reuses your Steam library and saves.

The Finder app is ad hoc signed and has no Apple notarization. Gatekeeper may
block the app downloaded from GitHub. The **ZIP installer** is also available.
Extract the ZIP if your browser has left it compressed, then open Terminal in
the extracted folder and run:

```sh
cd installer
./install.sh
```

New users sign in to Windows Steam and install XCOM: Enemy Unknown with Enemy
Within to Steam’s default library. Return to the app or open the Desktop
shortcut again to play. [Installation, checksums and troubleshooting](installer/README.md).

## Performance

With the same Mach9 runtime, an M1 Max on macOS 27.3 ran the Meld tutorial at **100.9 FPS median
and 102.2 FPS average** at 1728×1117 fullscreen, High graphics, VSync off and
120 Hz. The capture spans 4 minutes 40 seconds after skipping the first
minute. See [validation and limits](release/VALIDATION.md).

The FPS box and session CSV are opt-in. Use the app checkbox, or pass `--hud`
for both and `--fps` for CSV only from Terminal. [Release notes](release/RELEASE-NOTES.md).

Credit to Alexander Theissen and the Mach9, Wine, FEX, Wine Mono and mtld3d
contributors. The [upstream stride fix](https://github.com/athei/mtld3d/pull/1063)
carries our GPU binding contribution. XCOM is by Firaxis and 2K. This is an
independent community project. [Licences](installer/LICENSE-NOTE.md) ·
[Security and issue reporting](SECURITY.md).
