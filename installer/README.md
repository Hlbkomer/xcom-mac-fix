# Install and play

Requires an Apple Silicon Mac, macOS 27 or later, a Steam copy of XCOM: Enemy
Unknown with Enemy Within and about 25 GB free. Run from a native Terminal
session. The installer uses macOS command-line tools and ships the two small
launcher helpers, so setup needs neither a Python installation nor a compiler.

```sh
./install.sh --dry-run
./install.sh
```

The installer downloads official Mach9 v0.8.1, Wine Mono 11.3.0 and Valve's
Windows Steam installer. It creates a new prefix in:

```text
~/Library/Application Support/XCOM Mac Fix Mach9
```

Open **XCOM Enemy Within (Mach9).command** from the Desktop. Steam opens for
first-time sign-in. Install XCOM: Enemy Unknown and its Enemy Within expansion
using the default library. Open the launcher again when Steam has finished. It
starts the Steam copy and selects Enemy Within in the game's launcher. If the
game's launcher stays open, select **Enemy Within** in its window.

Keep the Terminal launcher open while playing. Quit through the game menu. If
this session opened Steam, it gives Steam time to sync and requests shutdown.
Close any remaining Wine Steam client before switching to another runtime.

Use the game's Video options for fullscreen. 1728×1117 fullscreen was verified
on the test Mac. Keep Ambient Occlusion enabled to reproduce the tested setup.
The installed game uses the Apple adapter by default.

## FPS counter and CSV

Both are off for a fresh installation. From Terminal:

```sh
"$HOME/Library/Application Support/XCOM Mac Fix Mach9/play.sh" --hud
```

Use `--fps` for CSV without the box. Session files are in the installation's
`logs/` folder. CSV contains timestamped FPS interval samples. Each game launch
gets its own folder, and you can remove older session folders after exiting.

## Existing installations and saves

The old Wine/Metal, CrossOver, and v0.5.2 installations can stay alongside this
one. Install the game in the new Steam library, then restore from Steam Cloud
if it has the saves you want. Check the timestamps before resolving a cloud
conflict. To copy saves manually, exit both Steam clients, back up both save
folders and copy the files from the old `SaveData` directory into the new one.
In Finder, open the Mach9 installation folder and navigate to:

```text
prefix/drive_c/users/<your macOS username>/Documents/My Games/XCOM - Enemy Within/XComGame/SaveData
```

Create `SaveData` if needed after the first game launch. On the old free Wine
setup the saves usually live under `~/Documents/My Games/XCOM - Enemy Within/`.
The installer keeps the new Windows Documents directory inside its prefix.

## Troubleshooting and removal

- To open just the Windows Steam client, run the launcher with `--steam`.
- If Steam returns to Play, use **Properties → Installed Files → Verify integrity
  of game files**. Confirm that Enemy Within is installed under DLC. Release
  v0.6.0 installs Wine Mono because the XCOM launcher needs it.
- If Steam opens in another Wine setup, exit that client before launching Mach9.
- For a setup check without starting Wine, use `play.sh --check`.
- `install.sh --no-desktop` installs without creating a shortcut.
- To remove v0.6.0, exit its game and Steam, back up local saves, then move the
  Mach9 installation folder and its Desktop shortcut to the Trash.

See the [technical notes](TECHNICAL.md) and [validation record](../release/VALIDATION.md).
