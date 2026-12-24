# Technical notes

The installer pins the Mach9 v0.8.1 ARM64 runtime. FEX translates XCOM's x86
instructions and Wine provides Windows APIs. Mach9's bundled mtld3d v0.19.1
implements D3D9 on Metal. XCOM remains the original Windows executable.

The [upstream vertex-stream fix](https://github.com/athei/mtld3d/pull/1063)
has been in mtld3d since v0.12.0. It fetches crossing attributes through a
separate GPU buffer binding at the original stride. The installer uses
Mach9's renderer as shipped. The default Apple identity worked in both the
focused check and the tactical session. Coverage for other missions is open.

Mach9 v0.8.1 omits Wine Mono. Its matching ARM64 Mono package is installed in
the prefix before Steam, enabling the managed XCOM launcher and the game's
DirectX prerequisite installer. Steam installs and verifies the licensed game.
The launcher asks Steam to run app 200510 and selects the expansion through
XCOM's launcher window. A per-game Mach9 compatibility rule selects mtld3d and
adds Metal HUD logging only when capture is requested. The Mac FPS helper
converts HUD intervals into a box and CSV.

The Finder app uses its bundled launcher with the installed Mach9
environment. This lets users replace the app and continue using the same
Steam prefix. The ZIP installer also updates the Desktop launcher's script
in place on a 0.6 or 0.7 installation. An open Steam session can reuse its last
successful sign-in. A cold start waits for Steam to finish signing in.

Retina Mode uses the prefix-wide Wine Mac Driver `RetinaMode` setting. The
launcher applies a changed value only after the current Wine session exits.
Keeping the same mode allows Play to reuse an open Steam session. The game
still controls its fullscreen rendering resolution.

The launcher confirms Metal startup using the Direct3D 9 and ARM64 backend
messages in a fresh renderer log. It accepts both tested renderer versions
and depends on the presence and format of those messages.

Build instructions for `fpsbar` and `xclick.exe` are in their source files
under `tools/`. The release archive contains both source files and the checked
binaries. The installer checks their hashes before using them.

To build the Finder app on Apple Silicon with the macOS 27 SDK, run the
following from the source checkout. The build verifies the extracted archive
against its file checksum manifest and uses its installer payload.

```sh
mac-app/build.sh /path/to/xcom-mac-fix-0.8.0 /path/to/new-build-directory
```

The default build creates an ad hoc signed app for local testing. For a
distribution build, set `XCOM_SIGN_IDENTITY` to a Developer ID Application
identity from `security find-identity -v -p codesigning`. This signs the app
and FPS helper with hardened runtime and updates the helper checksum in the
bundled installer. Both builds produce a Swift build cache alongside the app.

For distribution, package the signed app and an Applications shortcut in a
read-only UDZO DMG. Sign the DMG with the same Developer ID, submit it with
`notarytool`, and staple the ticket after Apple accepts it. Generate the
SHA-256 checksum after stapling. See
[Apple’s distribution guide](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution).
