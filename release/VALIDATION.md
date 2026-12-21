# v0.6.0 validation

- M1 Max, macOS 27.3, Mach9 v0.8.1 and bundled mtld3d v0.19.1. The focused
  i386 short-stride test passed with both adapter settings. The tactical logs
  show that the upstream crossing vertex attribute path ran.
- Steam verified the game and installed its prerequisites after Wine Mono
  11.3.0 ARM64 was installed. Enemy Within launched through Steam.
- Two 180-second tactical windows on the same save had normal visuals and
  clean exits. Median FPS was 105.4 with NVIDIA spoofing and 106.0 with the
  default Apple adapter. Logs confirm the adapter identities and same map.
- At 1312×848 windowed with Ambient Occlusion and dynamic shadows enabled,
  one minute on the same save measured 106.1 FPS median on Mach9 with the
  Apple adapter and 51.6 on the older daily Wine/Metal setup. The owner
  confirmed the save match. Camera position was not recorded independently.
  The setups also differ in graphics overrides and renderer versions.
- The owner played at 1728×1117 fullscreen with a 60 Hz display mode and the
  default Apple adapter. The owner confirmed in-game VSync was enabled.
  The renderer log confirms the fullscreen back buffer and a successful reset.
  The session logged 1,424 FPS samples
  over 24 minutes and 6 seconds from first to last sample. After trimming the
  first 60 seconds of capture, 1,370 samples span 23 minutes and 15 seconds,
  with 59.9 FPS median and 55.3 FPS average. This normal play session includes
  tactical missions, headquarters and loading. The FPS box was visible and
  the game log records a clean exit.

A clean temporary-home installation verified the downloaded runtime signature,
installed Wine Mono and Windows Steam, created the Desktop launcher and
reached the Steam sign-in screen after client updates. No account was used in
that installation check.

These gameplay results use the staged Mach9 setup. They cover one Mac and
selected tactical scenes. Enemy Unknown without the expansion and broader
campaign stability are outside the current validation.
