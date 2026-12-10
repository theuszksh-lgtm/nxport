#!/bin/bash
# NXPort MK8 adapter, 2026-12-10. Uses unmodified Mush8 GPL-3.0 engine.
set -euo pipefail
umask 077
if [[ $# != 2 ]]; then echo "Usage: bash build-local.sh /path/to/authorized-inputs /path/to/new-build-directory" >&2; exit 2; fi
[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || { echo "Apple Silicon Mac required." >&2; exit 1; }
for tool in git cargo rustup xcodegen xcodebuild xcrun python3; do command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }; done
xcrun --sdk iphoneos --show-sdk-version
xcrun --sdk iphoneos --find metal >/dev/null
INPUT="$(cd "$1" && pwd -P)"
for f in base.nsp update.nsp prod.keys; do [[ -f "$INPUT/$f" && -s "$INPUT/$f" ]] || { echo "Missing authorized input: $f" >&2; exit 1; }; done
[[ -d "$INPUT/Firmware" ]] || { echo "Missing Firmware directory" >&2; exit 1; }
[[ ! -e "$2" ]] || { echo "Choose a new build directory (no overwrites)." >&2; exit 1; }
mkdir -p "$2"
WORK="$(cd "$2" && pwd -P)"
git clone https://github.com/c22dev/mush8.git "$WORK/engine"
cd "$WORK/engine"
git checkout --detach 89dc8043aec20bd9fc5f58964787ab5b4f26c31b
# Keep local inputs out of version control and out of remote builds.
printf '\n/base.nsp\n/update.nsp\n/prod.keys\n/Firmware\n/dlc.nsp\n' >> .git/info/exclude
for f in base.nsp update.nsp prod.keys Firmware; do ln -s "$INPUT/$f" "$f"; done
if [[ -f "$INPUT/dlc.nsp" ]]; then ln -s "$INPUT/dlc.nsp" dlc.nsp; fi
rustup toolchain install 1.98.1 --profile minimal --target aarch64-apple-ios
export BUNDLE_ID=dev.nxport.mk8 IPA_NAME=NXPort-A16 FREE=1
# The engine builds a separate IPA, and prepares ASTC assets for A16.
bash make-ios.sh --ipa --romfs
IPA="$WORK/engine/build/Mush8-NXPort-A16.ipa"
PREP="$WORK/engine/work/prepared_ios.noindex/prepared"
[[ -s "$IPA" && -s "$PREP/romfs.bin" ]] || { echo "Build output missing" >&2; exit 1; }
python3 - "$IPA" <<'PY'
import sys,zipfile,plistlib
with zipfile.ZipFile(sys.argv[1]) as z:
    names=z.namelist()
    pl=[n for n in names if n.startswith('Payload/') and n.count('/')==2 and n.endswith('/Info.plist')]
    if len(pl)!=1: raise SystemExit('Invalid IPA bundle')
    info=plistlib.loads(z.read(pl[0]))
    if info.get('CFBundleIdentifier')!='dev.nxport.mk8': raise SystemExit('Unexpected bundle ID')
    exe=pl[0].rsplit('/',1)[0]+'/'+info['CFBundleExecutable']
    if exe not in names: raise SystemExit('Missing executable')
    if any(n.rsplit('/',1)[-1].lower() in ('prod.keys','title.keys') for n in names): raise SystemExit('Unexpected key file in IPA')
PY
echo "Local IPA: $IPA"
echo "Local prepared assets: $PREP"
echo "Sign with your own Apple identity; do not distribute game-derived outputs."
