# Build NXPort MK8 locally

This is a build adapter, not an independently rewritten engine. It pins the upstream Mush8 GPL-3.0 source and preserves its notices. Upstream: https://github.com/c22dev/mush8/tree/89dc8043aec20bd9fc5f58964787ab5b4f26c31b

Requires Apple Silicon Mac, Xcode 26 with Metal Toolchain, Rust, xcodegen and authorized local Switch inputs (base.nsp, update.nsp version 4.0.1 or 3.0.5, prod.keys, Firmware/, optional dlc.nsp). Install Metal component with Xcode if missing. Run:

    bash ports/mk8/build-local.sh /path/to/inputs /path/to/new-build-directory

The wrapper sets a separate bundle ID and invokes the original iOS build with ASTC preparation. It produces an ad-hoc IPA that still requires valid Apple signing and separately prepared assets. Follow upstream device import instructions. Do not upload proprietary game data, credentials, prepared assets or game-derived binaries to GitHub Actions or share them. Keep the build directory private. No new game engine changes or measured optimization are claimed; the profile's fps and resolution are targets only. Build wrapper not yet tested on macOS.

For source redistribution, preserve GPL-3.0 and upstream notices, identify modifications and provide corresponding source as required. The source engine is fetched separately; the SideInstaller code is not linked.
