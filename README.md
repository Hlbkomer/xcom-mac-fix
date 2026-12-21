# XCOM Mac Fix

**[Download v0.6.0 — Mach9 prerelease](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.6.0)**

Play the Steam Windows version of **XCOM: Enemy Within** on Apple Silicon with
Mach9. Mach9 uses ARM64 Wine and FEX to run the original 32-bit game, and its
bundled mtld3d draws Direct3D 9 through Metal. The upstream renderer includes
the fix for XCOM's fog edges and movement highlights.

**v0.6.0 is a prerelease for Apple Silicon on macOS 27 or later.** You need a
Steam account that owns XCOM: Enemy Unknown and the Enemy Within expansion,
an internet connection and about 25 GB of free space. For older macOS, see the
[Rosetta v0.5.2 release](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.5.2).

Download the zip and checksum from [v0.6.0](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.6.0).
Open Terminal in the download folder and run:

```sh
shasum -a 256 -c xcom-mac-fix-0.6.0.zip.sha256
unzip xcom-mac-fix-0.6.0.zip
cd xcom-mac-fix-0.6.0/installer
./install.sh
```

Open **XCOM Enemy Within (Mach9).command** on your Desktop. Sign in to the
Windows Steam client, then install XCOM: Enemy Unknown with Enemy Within to
Steam's default library. Open the shortcut again when installation finishes.
The launcher selects Enemy Within. [Install, migrate saves and troubleshoot](installer/README.md).

On an M1 Max with macOS 27.3, both 1728×1117 fullscreen sessions exited cleanly.
With in-game VSync off, High settings and the display at 120 Hz, the run
recorded **100.9 FPS median and 102.2 average** over about 4 minutes 40 seconds.
The earlier run with VSync on at 60 Hz recorded **59.9 FPS median and 55.3
average** over about 23 minutes. Both skip the first minute of capture. The
sessions used different scenes and display refresh rates.
A separate one-minute, same-save comparison at 1312×848 windowed recorded
**106.1 FPS median on Mach9 versus 51.6 on the previous Wine/Metal setup**.
See [validation and limits](release/VALIDATION.md).

The FPS box and session CSV are opt-in. Pass `--hud` for both or `--fps` for
CSV only. The new installer creates a separate prefix, so existing v0.5.2
installations can serve as fallbacks. [Release notes](release/RELEASE-NOTES.md).

Credit to Alexander Theissen and the Mach9, Wine, FEX, Wine Mono and mtld3d
contributors. The [upstream stride fix](https://github.com/athei/mtld3d/pull/1063)
carries our GPU binding contribution. XCOM is by Firaxis and 2K. This is an
independent community project. [Licences](installer/LICENSE-NOTE.md) ·
[Security and issue reporting](SECURITY.md).
