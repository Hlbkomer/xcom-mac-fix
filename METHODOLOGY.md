# Test methodology

Use one loaded tactical save and camera position. Match resolution, window
mode, graphics, refresh rate, brightness and power mode. Keep Ambient
Occlusion enabled. Give the scene 30 seconds to warm up after refocusing.
Measure a fixed window and quit normally. Watch fog edges, movement overlays,
dynamic lights, shadowing, audio, input and freezes.

The FPS logger samples Metal HUD counters at intervals of roughly one second.
Report median and average FPS and the sample count. Use per-frame timestamps
for a true frame-time percentile. Compare the same tactical map, confirm the
same save, and record any camera or setting uncertainty. One window per setup
is a preliminary comparison. A complete-stack comparison includes translation,
renderer version, graphics overrides and cache differences.

The [validation record](release/VALIDATION.md) records the current evidence and
which steps still need broader testing. Historical Rosetta experiments and the
original installer are available in [v0.5.2](https://github.com/Hlbkomer/xcom-mac-fix/tree/v0.5.2).
