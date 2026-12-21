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
- Both fullscreen sessions used 1728×1117 and the default Apple adapter.
  The renderer log confirms the resolution, refresh rate and VSync state.
  The owner confirmed High graphics for the VSync-off run. Both game logs
  record clean exits and both captures had a visible FPS box.

| In-game VSync | Display | Sample span | Samples | Median FPS | Average FPS |
| --- | ---: | ---: | ---: | ---: | ---: |
| On | 60 Hz | 23 min 15 sec | 1,370 | 59.9 | 55.3 |
| Off, High graphics | 120 Hz | 4 min 40 sec | 301 | 100.9 | 102.2 |

The table uses CSV samples from 60 seconds into capture through the end of
each run. The VSync-on session included tactical missions, headquarters and
loading. The VSync-off session covered the Meld tutorial mission. Restricting
both CSVs to capture seconds 60–300 gives 59.9 median and 59.9 average FPS with
VSync on, and 100.6 median and 100.7 average FPS with VSync off. The different
scenes and refresh rates prevent attributing the difference to VSync alone.
The intervening session switched VSync off near the end and is excluded.

A clean temporary-home installation verified the downloaded runtime signature,
installed Wine Mono and Windows Steam, created the Desktop launcher and
reached the Steam sign-in screen after client updates. No account was used in
that installation check.

These gameplay results use the staged Mach9 setup. They cover one Mac and
selected tactical scenes. Enemy Unknown without the expansion and broader
campaign stability are outside the current validation.
