#!/usr/bin/env bash
# Jalankan di Mac (Xcode terpasang). Menghasilkan IPA TANPA tanda tangan di
# build-ios/MW3.ipa; tanda tangani lewat Sideloadly/AltStore dengan Apple ID
# Anda, atau lewat Xcode. Belum pernah dijalankan; harapkan perbaikan kecil.
#
#   ios/build-ipa.sh [path/ke/libmw3.dylib]
#
# Argumen opsional: library game hasil recompile dari ISO Anda sendiri, yang
# disematkan ke Frameworks sebelum dikemas.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/build-ios"
GAME_LIB="${1:-}"

cmake -S "$ROOT" -B "$BUILD" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DMW2_IOS_BUNDLE_ID="${MW2_IOS_BUNDLE_ID:-com.contoh.mw3}"

xcodebuild -project "$BUILD"/*.xcodeproj -scheme mw2 -configuration Release \
    -sdk iphoneos -derivedDataPath "$BUILD/derived" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build

APP="$(find "$BUILD/derived" -name '*.app' -path '*Release-iphoneos*' | head -1)"
[ -n "$APP" ] || { echo "tidak menemukan .app hasil build" >&2; exit 1; }

if [ -n "$GAME_LIB" ]; then
    mkdir -p "$APP/Frameworks"
    cp "$GAME_LIB" "$APP/Frameworks/"
fi

rm -rf "$BUILD/Payload" "$BUILD/MW3.ipa"
mkdir -p "$BUILD/Payload"
cp -R "$APP" "$BUILD/Payload/"
(cd "$BUILD" && zip -qry MW3.ipa Payload)
echo "IPA: $BUILD/MW3.ipa"
echo "Tanda tangani dengan Sideloadly/AltStore, lalu di iPhone: aktifkan Developer Mode"
echo "(Pengaturan > Privasi & Keamanan) dan percayai profil developer"
echo "(Pengaturan > Umum > VPN & Manajemen Perangkat)."
