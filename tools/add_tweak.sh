#!/bin/zsh
# add_tweak.sh <tweak folder (Theos project)> [name]
# Compiles a tweak for jinsb: Logos (.x/.xm) and plain .m/.mm/.c sources -> arm64e assembly in
# jinsb/Tweaks/<name>/, which Xcode assembles into the app. The tweak's source is used unchanged:
# RLTweak.h is force-included and tools/tweak_asm.py redirects classes and constructors (see there).
set -e
SRC=${1:?usage: add_tweak.sh <tweak folder> [name]}; SRC=$(cd "$SRC" && pwd); NAME=${2:-$(basename "$SRC")}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; APP="$ROOT/jinsb"; DST="$APP/Tweaks/$NAME"
LOGOS=${THEOS:-$HOME/theos}/bin/logos.pl; [ -f "$LOGOS" ] || { echo "logos.pl not found (set THEOS)"; exit 1; }
SDK=$(xcrun --sdk iphoneos --show-sdk-path); TMP=$(mktemp -d); rm -rf "$DST"; mkdir -p "$DST"
ARC=-fobjc-arc; [ -f "$SRC/Makefile" ] && ! grep -q -- "-fobjc-arc" "$SRC/Makefile" && ARC=""
CF=(-arch arm64e -miphoneos-version-min=15.0 -isysroot "$SDK" -S -Os -g0 -fmodules -fno-objc-msgsend-selector-stubs $ARC -I"$SRC" -I"$APP" -include "$APP/RLTweak.h"
    -DTHEOS_PACKAGE_INSTALL_PREFIX='"/var/jb"'                  # (Theos defines it; no such folder on a stock device)
    -fmacro-prefix-map="$SRC/"= -fmacro-prefix-map="$TMP/"=     # __FILE__ in the tweak's log lines: relative to its folder
    -Wno-deprecated-declarations -Wno-unused -Wno-objc-method-access -Wno-incomplete-implementation -Wno-unguarded-availability ${=TWEAK_CFLAGS})
n=0
# sources: the files of the tweak folder itself, else (a project that keeps them in subfolders, Makefile "find src ...")
# every source below it except the preference bundle and build output
files=("$SRC"/*.x(N) "$SRC"/*.xm(N) "$SRC"/*.m(N) "$SRC"/*.mm(N) "$SRC"/*.c(N))
[ ${#files} -gt 0 ] || files=("$SRC"/**/*.(x|xm|m|mm|c)(N)); files=(${files:#$SRC/(Prefs|.theos|packages|layout|obj)/*})
dup=$(for f in $files; do b=$(basename "$f"); echo ${b%.*}; done | sort | uniq -d); [ -z "$dup" ] || { echo "two sources with the same name: $dup"; exit 1; }
for f in $files; do
  base=$(basename "$f"); stem=${base%.*}; in="$f"; CFF=("${CF[@]}" -iquote "$(dirname "$f")")     # "../Manager/X.h" of a preprocessed Logos file
  case "$f" in
    *.x)  in="$TMP/$stem.m";  perl "$LOGOS" "$f" | sed -e 's|[<"]substrate.h[>"]|"substrate.h"|' > "$in" ;;
    *.xm) in="$TMP/$stem.mm"; perl "$LOGOS" "$f" | sed -e 's|[<"]substrate.h[>"]|"substrate.h"|' > "$in" ;;
  esac
  out="$DST/${NAME}_${stem}.s"
  xcrun --sdk iphoneos clang "${CFF[@]}" "$in" -o "$out" 2>&1 | grep -E "error|warning: .*(incompatible|undeclared)" || true
  [ -s "$out" ] || { echo "compile failed: $base"; xcrun --sdk iphoneos clang "${CFF[@]}" "$in" -o "$out" 2>&1 | grep -B2 -A6 "error" | head -40; exit 1; }
  n=$((n+1))
done
[ $n -gt 0 ] || { echo "no source file in $SRC"; exit 1; }
python3 "$ROOT/tools/tweak_asm.py" "$APP/RLLocalClasses.h" "$DST"/*.s
rm -rf "$TMP"; echo "tweak $NAME: $n file(s) in $DST"
