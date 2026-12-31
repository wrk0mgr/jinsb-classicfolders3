#!/bin/zsh
# make_unsigned_ipa.sh <built .app> <output .ipa>
# Creates an unsigned universal IPA containing BOTH arm64e (subtype 2) and arm64e.x1 (subtype 12) slices
# (required on iPhone 18 / iPhone19,x / iPhone Duo devices so the binary shares the system shared cache),
# ready to be signed and sideloaded on Windows/macOS with a signing tool that preserves arm64e.
set -e
APP=${1:?usage: make_unsigned_ipa.sh <built .app> <output .ipa>}
OUT_IPA=${2:?usage: make_unsigned_ipa.sh <built .app> <output .ipa>}
NAME=$(basename "$APP" .app)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/Payload" "$(dirname "$OUT_IPA")"
cp -R "$APP" "$WORK/Payload/$NAME.app"
X="$WORK/Payload/$NAME.app"

rm -rf "$X/_CodeSignature" "$X/embedded.mobileprovision"
codesign --remove-signature "$X/$NAME" 2>/dev/null || true
strip -S "$X/$NAME" 2>/dev/null || true

cp "$X/$NAME" "$WORK/$NAME.arm64e"
cp "$X/$NAME" "$WORK/$NAME.x1"
python3 - "$WORK/$NAME.x1" <<'PY'
import sys, struct
p = sys.argv[1]
d = bytearray(open(p, 'rb').read())
magic, cputype = struct.unpack_from('<II', d, 0)
assert (magic, cputype) == (0xfeedfacf, 0x100000c), f'not a thin arm64 Mach-O: {hex(magic)} {hex(cputype)}'
sub = struct.unpack_from('<I', d, 8)[0]
assert (sub & 0xffffff) == 2, f'not arm64e (subtype={sub & 0xffffff})'
struct.pack_into('<I', d, 8, (sub & 0xff000000) | 12)
open(p, 'wb').write(d)
PY

lipo -create "$WORK/$NAME.arm64e" "$WORK/$NAME.x1" -output "$X/$NAME"
echo "Mach-O slices in $NAME:"
lipo -detailed_info "$X/$NAME" | grep -E "architecture|cputype|cpusubtype"

OUT_ABS=$(cd "$(dirname "$OUT_IPA")" && pwd)/$(basename "$OUT_IPA")
rm -f "$OUT_ABS"
(cd "$WORK" && zip -qry "$OUT_ABS" Payload)
echo "Created unsigned universal IPA: $OUT_ABS"
