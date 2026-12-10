# MW3 — NXPort first game target

Upstream: https://github.com/dxmxlxtxxn/mw3nx/tree/3e79c6326a63884d7b3355f755e543d78770dcb3 (GPL-3.0).
Credits: dxmxlxtxxn, kyokoxdev/mw2nx, ReXGlue and upstream contributors.

Status: research / platform bring-up, not playable. Keep the GPL port as a separate executable/IPA; NXPort is the optional installer. Do not merge with SideInstaller's restricted-license code.

## Why direct recompilation
The upstream release uses two Switch programs and Mesa NVK. NXNative's ordinary NVN translation is not a verified route for this Vulkan homebrew. The upstream SDK recognizes macOS but has no explicit iOS target; its Apple branch is not evidence of iOS compatibility.

## Milestones
1. Compile a standalone iOS ARM64 host probe (no game data); verify Metal, controller input, sandbox files and audio.
2. Audit SDK platform selection, Mach-O symbols, guest memory mapping, thread primitives, filesystem and exception handling for iOS. Do not assume macOS APIs work on iOS.
3. Replace Switch NVK with MoltenVK and validate required formats, features and shader translation; provide fallbacks for unsupported BC textures on A16.
4. Replace libnx input, audio, display and appletExecuteProgram with iOS-native interfaces. Start with multiplayer offline; disable public lobby and telemetry by default.
5. Generate game code and shaders locally from the user's own Xbox 360 USA disc and TU24, following MW3-specific README (older building.md describes MW2 and is not authoritative for MW3).
6. Boot menu, then one private match, then campaign. Profile memory and thermal state before selecting resolution/fps targets.
7. Package separate signed IPA via NXPort installer when implemented.

No game data, generated game code, shaders, keys or credentials in GitHub. No performance claims for iPhone until measured.

## Current blocker
Upstream only targets Switch for the game build. iOS runtime and Vulkan portability remain unimplemented. The NXPort 0.1 CI is separate and does not compile MW3.
