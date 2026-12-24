# 0.8 validation

## 0.8 Mac app playtest

- On a 16-inch M1 Max MacBook Pro with macOS 27.3.1, the app enabled
  Retina Mode and started Windows Steam. Enemy Within initialized mtld3d
  0.20.0 on ARM64 and successfully recreated its Direct3D 9 back buffer
  at **3456×2234 fullscreen**. The renderer logged full render scale,
  a 120 Hz display, and VSync on. The tester reported that it worked great.
- Steam recorded exit code 0 and completed its Cloud upload before the
  launcher closed Steam. The app saved the renderer log. FPS capture was off.

## 0.7 Mac app baseline

- On the M1 Max test Mac with macOS 27.3, the tester installed the local
  preview and played through Steam. With the updated app, **Play Enemy
  Within** opened Steam from closed and used the existing game files.
- Steam tracked the Enemy Within process and recorded exit code 0. The
  session log shows mtld3d v0.19.1 initialized as ARM64. Steam Cloud finished
  syncing before Steam shut down. FPS capture was off for this launch.
- Simulated launcher tests covered an already-signed-in Steam client.
  The local playtest covered a cold start. A live run with Steam already
  open and gameplay launched from the downloaded notarized app remain unverified.
- The published DMG was downloaded from GitHub and checked against its
  SHA-256 file. Its stapled Apple ticket validated, and Gatekeeper accepted
  the DMG. Gatekeeper also accepted the app mounted from the verified DMG.

## Native Retina test

On the 16-inch M1 Max MacBook Pro, Mach9 v0.8.1 and mtld3d v0.19.1
successfully changed the fullscreen D3D9 back buffer from 1728×1117 to
**3456×2234** with Wine Retina Mode enabled. The tester reported that the
game looked great and that the UI and mouse clicks worked correctly.
The game exited with code 0.

At native resolution with VSync off on the 60 Hz display, a 33-sample
segment recorded **54.0 FPS median and 55.4 FPS average**. This was a
short playtest with different display settings from the 120 Hz benchmark.
The run used the standalone Retina test launcher. The later 0.8 app playtest
above verified the checkbox through a full session.

A later app test with Retina Mode off ran at 1728×1117 on mtld3d 0.20.0
and exited with code 0. The game launched successfully, but the launcher
reported a timeout because its renderer check required mtld3d 0.19.1. The
updated check recognizes the Direct3D 9 and native ARM64 Metal startup
messages on both versions. It also passes against the actual 0.20.0 log
from the affected run.

## Mach9 performance and compatibility

These 0.6 results apply to the Mach9 runtime also pinned by 0.8.

- M1 Max, macOS 27.3, Mach9 v0.8.1 and bundled mtld3d v0.19.1. The focused
  i386 short-stride test passed with both adapter settings. The tactical logs
  show that the upstream crossing vertex attribute path ran.
- Steam verified the game and installed its prerequisites after Wine Mono
  11.3.0 ARM64 was installed. Enemy Within launched through Steam.
- Tactical checks exercised the upstream short-stride fix and confirmed
  normal visuals with the default Apple adapter.
- In the Meld tutorial, the M1 Max recorded **100.9 FPS median and 102.2 FPS
  average** at 1728×1117 fullscreen, High graphics, in-game VSync off and
  120 Hz, using the default Apple adapter. The renderer log confirms the
  resolution, refresh rate and VSync state. The capture spans 4 minutes
  40 seconds with 301 FPS interval samples after excluding the first minute.
  The FPS box was visible and the game log records a clean exit.

A v0.6.0 clean temporary-home installation verified the downloaded runtime signature,
installed Wine Mono and Windows Steam, created the Desktop launcher and
reached the Steam sign-in screen after client updates. No account was used in
that installation check.

These gameplay results use the staged Mach9 setup. They cover one Mac and
selected tactical scenes. Enemy Unknown without the expansion and broader
campaign stability are outside the current validation.
