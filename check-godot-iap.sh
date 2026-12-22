#!/bin/bash
# Checks a zip that build-godot-iap.sh made, against the original plugin. Run it after build-godot-iap.sh, on a Mac.
#   ./check-godot-iap.sh 4.6.2
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "error: $*" >&2; exit 1; }
[ $# = 1 ] || fail "usage: ./check-godot-iap.sh <version>"
version=$1
ours=work/out/godot-iap-iOS-simulator-v$version.zip
original=work/downloads/godot-iap-$version.zip
for zip in "$ours" "$original"; do [ -f "$zip" ] || fail "no $zip, run build-godot-iap.sh first"; done

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
unzip -q "$ours" -d "$dir/ours"
unzip -q "$original" -d "$dir/original"
addon=addons/godot-iap
[ -s "$dir/ours/$addon/godot-iap-LICENSE.txt" ] || fail "no licence"
[ -s "$dir/ours/$addon/THIRD_PARTY_NOTICES.md" ] || fail "no third-party notices"

# The frameworks that a library needs, without the version numbers. The system libraries in /usr/lib depend on
# the Xcode version, so they are not compared.
needs() { xcrun otool -L "$1" | tail -n +2 | awk '$1 !~ "^/usr/lib/" { print $1 }' | sort; }

for name in GodotIap SwiftGodotRuntime; do
  framework=$addon/bin/ios/$name.framework
  library=$dir/ours/$framework/$name
  # Our files must be in the same folders as the original files, or they do not replace them
  [ -f "$dir/original/$framework/$name" ] || fail "$name: the original plugin has no $framework"
  [ -f "$library" ] || fail "$name: no simulator library"
  [ "$(xcrun lipo -archs "$library")" = arm64 ] || fail "$name: the library is not arm64"
  # Platform 7 is the iOS simulator
  platform=$(xcrun otool -l "$library" | awk '/LC_BUILD_VERSION/ { found = 1 } found && $1 == "platform" { print $2; found = 0 }')
  [ "$platform" = 7 ] || fail "$name: the library is for platform $platform, not 7"
  diff <(needs "$dir/original/$framework/$name") <(needs "$library") || fail "$name: the library needs other frameworks than the original"
  plist() { plutil -extract "$1" raw -o - "$2/$framework/Info.plist"; }
  [ "$(plist CFBundleSupportedPlatforms.0 "$dir/ours")" = iPhoneSimulator ] || fail "$name: Info.plist is not for the simulator"
  for key in CFBundleExecutable CFBundleIdentifier CFBundlePackageType MinimumOSVersion; do
    [ "$(plist $key "$dir/ours")" = "$(plist $key "$dir/original")" ] || fail "$name: $key in Info.plist is different"
  done
done

# Godot starts the plugin with this function
symbols=$(xcrun nm -gU "$dir/ours/$addon/bin/ios/GodotIap.framework/GodotIap")
grep -q ' _godot_iap_entry_point$' <<< "$symbols" || fail "no godot_iap_entry_point"
echo "godot-iap $version: OK"
