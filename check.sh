#!/bin/bash
# Checks a zip that build.sh made, against the original plugin. Run it after build.sh, on a Mac.
#   ./check.sh SharePlugin 6.0
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "error: $*" >&2; exit 1; }
[ $# = 2 ] || fail "usage: ./check.sh <name> <version>"
name=$1 version=$2
ours=work/out/$name-iOS-simulator-v$version.zip
original=work/downloads/$name-iOS-v$version.zip
for zip in "$ours" "$original"; do [ -f "$zip" ] || fail "no $zip, run build.sh first"; done

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
unzip -q "$ours" -d "$dir/ours"
unzip -q "$original" -d "$dir/original"

# Our files must be in the same folder as the original files, or they do not replace them
folder=$(cd "$dir/original/res" && dirname "$(find ios/plugins -name "$name.release.xcframework")")
[ -s "$dir/ours/$folder/$name-LICENSE.txt" ] || fail "no licence"
objects() { xcrun ar -t "$1" | grep '\.o$' | sort; }

for variant in release debug; do
  framework=$dir/ours/$folder/$name.$variant.xcframework
  device=$framework/ios-arm64/$name.a
  simulator=$framework/ios-arm64-simulator/$name.a
  [ -f "$simulator" ] || fail "$variant: no simulator library"

  cmp "$device" "$dir/original/res/$folder/$name.$variant.xcframework/ios-arm64/$name.a" ||
    fail "$variant: the device library is not the original file"

  [ "$(xcrun lipo -archs "$simulator")" = arm64 ] || fail "$variant: the simulator library is not arm64"

  # Every object in the library must be for platform 7, the iOS simulator
  platforms=$(xcrun otool -l "$simulator" | awk '/LC_BUILD_VERSION/ { found = 1 } found && $1 == "platform" { print $2; found = 0 }')
  [ "$(sort -u <<< "$platforms")" = 7 ] || fail "$variant: the simulator library is for platform $(sort -u <<< "$platforms" | xargs), not 7"
  [ "$(grep -c . <<< "$platforms")" = "$(objects "$simulator" | grep -c .)" ] || fail "$variant: an object has no platform"

  # The same source files are in both libraries
  diff <(objects "$device") <(objects "$simulator") || fail "$variant: the two libraries have different objects"

  # Xcode reads this list to find the libraries
  plutil -convert json -o - "$framework/Info.plist" | grep -q '"SupportedPlatformVariant":"simulator"' ||
    fail "$variant: Info.plist does not list the simulator library"
  echo "$name $version, $variant: OK"
done
