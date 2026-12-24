# XCOM Mac Fix 0.8

- **Retina Mode** in the Mac app makes higher resolutions available in Enemy
  Within. Enable it before launch, then choose the resolution in **Options →
  Video**. Exit Windows Steam before changing modes. The option defaults to off.
- **Metal startup detection** now recognizes Direct3D 9 and ARM64 Metal
  initialization without requiring a specific mtld3d version. This fixes the
  false launch timeout seen with mtld3d 0.20.0.
- **New app icon** with a gold X, three four-point stars, and a globe.

## Install or upgrade

Open the notarized DMG and drag **XCOM Mac Fix** to **Applications**. If you
already use 0.6 or 0.7, replace the app and click **Play Enemy Within**. The app
reuses your Steam library, saves, and installed Mach9 runtime. The ZIP installer
also updates the existing Desktop launcher in place.

New users need Apple Silicon, macOS 27 or later, a Steam copy of XCOM: Enemy
Unknown with Enemy Within, and about 25 GB of free space. In the app, click
**Install**, then **Open Steam** to sign in and install your game. Fresh
installs use Mach9 v0.8.1. The FPS box and CSV capture are opt-in.
[Installation and checksums](https://github.com/Hlbkomer/xcom-mac-fix/blob/v0.8.0/installer/README.md).

## Tested

The 0.8 Mac app enabled Retina Mode and ran at **3456×2234 fullscreen**
on a 16-inch M1 Max MacBook Pro with mtld3d 0.20.0. The game exited with
code 0, Steam Cloud synced, and Steam shut down.

An earlier native-resolution run at 60 Hz with VSync off recorded **54.0 FPS
median and 55.4 FPS average** across 33 samples. The UI and mouse clicks
worked in that test. The 1728×1117 VSync-off run at 120 Hz recorded **100.9
FPS median and 102.2 FPS average** in the Meld tutorial. [Validation details](https://github.com/Hlbkomer/xcom-mac-fix/blob/v0.8.0/release/VALIDATION.md).

Thanks to athei and the Mach9, Wine, FEX, Wine Mono and mtld3d contributors.
The upstream stride fix landed in [mtld3d #1063](https://github.com/athei/mtld3d/pull/1063).
