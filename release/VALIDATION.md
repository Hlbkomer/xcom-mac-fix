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
- The owner tested 1728×1117 fullscreen successfully. Renderer logs confirm
  a 1728×1117 back buffer and a successful fullscreen reset. FPS status and
  CSV confirm that the box and logging worked for that session.

A clean temporary-home installation verified the downloaded runtime signature,
installed Wine Mono and Windows Steam, created the Desktop launcher and
reached the Steam sign-in screen after client updates. No account was used in
that installation check.

These gameplay results use the staged Mach9 setup. They cover one Mac and
selected tactical scenes. Enemy Unknown without the expansion and broader
campaign stability are outside the current validation.
