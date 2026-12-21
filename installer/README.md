# Install and play

You need an Apple Silicon Mac, macOS 27 or later, a Steam copy of XCOM: Enemy
Unknown with Enemy Within, internet access and about 25 GB free.

## Finder preview

1. Download the DMG from [v0.7.0](https://github.com/Hlbkomer/xcom-mac-fix/releases/tag/v0.7.0).
2. Open it and drag **XCOM Mac Fix** to **Applications**. Quit any old copy of
   the app before replacing it.
3. Open the app and click **Install** on a new setup. When setup finishes,
   click **Open Steam**, sign in, and install the game and expansion using
   Steam’s default library. Once the files are installed, the app offers **Play
   Enemy Within**.

The preview uses an ad hoc signature and has no Apple notarization. If
Gatekeeper blocks the download, use the ZIP installer below. See
[Apple’s guidance on opening downloaded apps](https://support.apple.com/en-us/102445).

## ZIP installer

Download and extract `xcom-mac-fix-0.7.0.zip`. Safari may extract it
automatically. If you have the original ZIP and want to verify it, download
the matching checksum and run `shasum -a 256 -c xcom-mac-fix-0.7.0.zip.sha256`
from the folder containing both files. The DMG has its own `.sha256` file.

In Terminal, enter the extracted `xcom-mac-fix-0.7.0/installer` folder and run:

```sh
./install.sh
```

Open **XCOM Enemy Within (Mach9).command** from the Desktop to sign in, install
the game and play. The installer uses macOS tools and includes its launcher
helpers. Use `--dry-run` to check the installation paths or `--no-desktop` to
skip creating the Desktop shortcut.

## Upgrades and gameplay

The app and ZIP installer both use
`~/Library/Application Support/XCOM Mac Fix Mach9`. A v0.6.0 Mach9 installation
keeps its existing Steam library, saves and runtime. Replacing the Finder app
uses the updated launcher in the bundle. Running the ZIP installer updates the
installed launcher used by the Desktop shortcut.

Keep the app window or Terminal launcher open during play. If the game’s
launcher stays open, select **Enemy Within** in its window. Quit through the
game menu. When the launcher opened Steam for the session, it gives Steam
time to sync and requests shutdown.

Use the game’s Video options for fullscreen. The tested settings were
1728×1117 fullscreen, High graphics, Ambient Occlusion on, VSync off and 120 Hz
with the default Apple adapter. [Validation record](../release/VALIDATION.md).

## FPS counter and logs

FPS capture defaults to off. Select **Show FPS and save a CSV during play** in
the app to turn on both for future launches. From Terminal, use:

```sh
"$HOME/Library/Application Support/XCOM Mac Fix Mach9/play.sh" --hud
```

Use `--fps` for CSV only. The installation’s `logs/` directory holds one
folder per launch, including the game’s renderer log and, when selected, the
FPS CSV. **Open Log** in the Finder app opens its latest setup or launch log.

## Save migration and removal

The older Wine/Metal, CrossOver and v0.5.2 installations use separate
libraries. Use Steam Cloud to restore your saves in the Mach9 Steam client.
Check timestamps before resolving any cloud conflict.

For manual migration, exit both Steam clients and back up both save folders.
Open the Mach9 installation folder in Finder and look under:

```text
prefix/drive_c/users/<your macOS username>/Documents/My Games/XCOM - Enemy Within/XComGame/SaveData
```

If needed, create `SaveData` after the first launch. Old free Wine saves
usually live under `~/Documents/My Games/XCOM - Enemy Within/`.

To uninstall, exit the game and Steam, back up your saves, then move the
installation folder, app and Desktop shortcut to the Trash as applicable.
The installation folder contains the downloaded game and local saves.

## Troubleshooting

- Exit other Wine or CrossOver sessions before using Mach9.
- Use **Open Steam** in the app or `play.sh --steam` from Terminal to open
  Windows Steam for repair or sign-in.
- If Steam returns to Play, confirm Enemy Within is installed under DLC and use
  **Properties → Installed Files → Verify integrity of game files**.
- Use `play.sh --check` to check installed files without opening Wine.
- When reporting an issue, share the relevant log lines with private
  information removed. [Reporting guide](../SECURITY.md).

See the [technical notes](TECHNICAL.md) for runtime details.
