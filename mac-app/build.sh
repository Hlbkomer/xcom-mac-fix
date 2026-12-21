#!/bin/bash
# Build the Finder preview from an extracted, checksummed release archive.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ]; then printf 'Usage: %s <extracted release directory> <new output directory>\n' "$0" >&2; exit 2; fi
identity="${XCOM_SIGN_IDENTITY:--}"
source="$(cd "$1" && pwd -P)"
(cd "$source" && /usr/bin/shasum -a 256 -c SHA256SUMS >/dev/null)
version="$(sed -n 's/^VERSION="\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)"$/\1/p' "$source/installer/install.sh")"
if [ -z "$version" ]; then printf 'Could not read the release version.\n' >&2; exit 1; fi
mkdir "$2"
out="$(cd "$2" && pwd -P)"
app="$out/XCOM Mac Fix.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
/usr/bin/ditto --noextattr "$source/installer" "$contents/Resources/installer"
icon_work="$(mktemp -d "${TMPDIR:-/tmp}/xcom-app-icon.XXXXXXXX")"
trap '/bin/rm -rf -- "$icon_work"' EXIT
iconset="$icon_work/AppIcon.iconset"
mkdir "$iconset"
for size in 16 32 128 256 512; do
  for scale in 1 2; do
    pixels="$((size * scale))"
    suffix=''
    if [ "$scale" = 2 ]; then suffix='@2x'; fi
    /usr/bin/sips -z "$pixels" "$pixels" "$here/AppIcon.png" \
      --out "$iconset/icon_${size}x${size}${suffix}.png" >/dev/null
  done
done
/usr/bin/iconutil -c icns "$iconset" -o "$contents/Resources/AppIcon.icns"
cat > "$contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>XCOM Mac Fix</string>
  <key>CFBundleDisplayName</key><string>XCOM Mac Fix</string>
  <key>CFBundleIdentifier</key><string>com.hlbkomer.xcom-mac-fix</string>
  <key>CFBundleExecutable</key><string>XCOMMacFix</string>
  <key>CFBundleIconFile</key><string>AppIcon.icns</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>27.0</string>
  <key>LSRequiresNativeExecution</key><true/>
</dict></plist>
PLIST
/usr/bin/xcrun swiftc -swift-version 6 -target arm64-apple-macos27.0 -O \
  -module-cache-path "$out/.swift-cache" "$here/XCOMMacFix.swift" -o "$contents/MacOS/XCOMMacFix"
/usr/bin/plutil -lint "$contents/Info.plist"
/usr/bin/xattr -d com.apple.FinderInfo "$app" 2>/dev/null || true
sign_flags=(--force --sign "$identity")
if [ "$identity" != - ]; then
  sign_flags+=(--timestamp --options runtime)
  installer="$contents/Resources/installer"
  fpsbar="$installer/mach9/bin/fpsbar"
  /usr/bin/codesign "${sign_flags[@]}" "$fpsbar"
  /usr/bin/codesign --verify --strict "$fpsbar"
  # The installer verifies the bundled helper by hash, including its signature.
  fpsbar_sha="$(/usr/bin/shasum -a 256 < "$fpsbar")"
  /usr/bin/sed -i '' "s/^FPSBAR_SHA=[[:xdigit:]]\{64\}$/FPSBAR_SHA=${fpsbar_sha%% *}/" "$installer/install.sh"
  /usr/bin/grep -qx "FPSBAR_SHA=${fpsbar_sha%% *}" "$installer/install.sh"
fi
/usr/bin/codesign "${sign_flags[@]}" "$app"
/usr/bin/codesign --verify --deep --strict "$app"
printf '%s\n' "$app"
