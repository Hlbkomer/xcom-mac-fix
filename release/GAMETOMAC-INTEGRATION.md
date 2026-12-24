# Launcher integration

The 0.8 recipe uses the [Mach9 v0.8.1 ARM64 runtime](https://github.com/athei/mach9/releases/tag/v0.8.1)
with its stock mtld3d v0.19.1. Use a dedicated Wine prefix on Apple Silicon with
macOS 27 or later. Install Wine Mono 11.3.0 ARM64 for XCOM's managed launcher,
then install the user's game through Windows Steam (app 200510). Use the default
Apple adapter and select Enemy Within in the Steam-launched XCOM launcher.
For higher fullscreen resolutions, set the prefix-wide Wine Mac Driver
`RetinaMode` before starting Windows Steam.

See the [installation guide](../installer/README.md) for the user flow and the
[technical notes](../installer/TECHNICAL.md) for the launcher and renderer.
