#!/bin/bash
# Builds the simulator version of godot-iap. Runs on a Mac with Xcode 26.5 or newer.
#   ./build-godot-iap.sh 4.6.2
# godot-iap uses .framework folders, which hold only one library. The result REPLACES the device library,
# so a game with these files works only in the simulator.
# The result is work/out/godot-iap-iOS-simulator-v<version>.zip
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "error: $*" >&2; exit 1; }
[ $# = 1 ] || fail "usage: ./build-godot-iap.sh <version>"
version=$1

line=$(awk -v v="$version" '$1 == v' godot-iap.txt)
[ -n "$line" ] || fail "godot-iap $version is not in godot-iap.txt"
read -r _ commit swiftgodot release_sha <<< "$line"

repo=hyodotdev/openiap
work=$PWD/work/godot-iap-$version
src=$work/src release=$work/release build=$work/build package=$work/package
mkdir -p work/downloads work/out
rm -rf "$work"
mkdir -p "$src" "$release" "$build" "$package"

# 1. The original plugin and its source code
zip=work/downloads/godot-iap-$version.zip
[ -f "$zip" ] || { curl -fsSL --retry 3 -o "$zip.part" "https://github.com/$repo/releases/download/godot-iap-$version/godot-iap-$version.zip" && mv "$zip.part" "$zip"; } ||
  fail "could not download godot-iap $version"
echo "$release_sha  $zip" | shasum -a 256 -c - > /dev/null || { rm -f "$zip"; fail "wrong checksum: $zip"; }
unzip -q "$zip" -d "$release"

# fetch <repo> <commit> <folder> [<path>...]: only the paths, if there are any
fetch() {
  local url=https://github.com/$1.git commit=$2 folder=$3
  shift 3
  git init -q "$folder"
  git -C "$folder" remote add origin "$url"
  [ $# = 0 ] || git -C "$folder" sparse-checkout set "$@"
  git -C "$folder" fetch -q --depth 1 --filter=blob:none origin "$commit"
  git -C "$folder" checkout -q FETCH_HEAD
}
fetch "$repo" "$commit" "$src" packages/apple libraries/godot-iap
# The plugin's Package.swift looks for SwiftGodot in this folder
fetch migueldeicaza/SwiftGodot "$swiftgodot" "$src/libraries/godot-iap/SwiftGodot"

# 2. Build the frameworks for the simulator, with the settings from the plugin's Makefile. Its linker flags are not
# here, because Xcode 26 does not know them.
log=$build/build.log
echo "Building godot-iap $version"
(cd "$src/libraries/godot-iap/ios-gdextension" && xcodebuild build -scheme GodotIap \
  -destination 'generic/platform=iOS Simulator' -configuration Release -derivedDataPath "$build/derived" \
  -skipMacroValidation -skipPackagePluginValidation \
  ARCHS=arm64 CLANG_ENABLE_CODE_COVERAGE=NO ENABLE_CODE_COVERAGE=NO SWIFT_ENABLE_CODE_COVERAGE=NO) \
  > "$log" 2>&1 || { grep -E '(error|xcodebuild): ' "$log" | sort -u | cut -c1-500 >&2 || true; fail "the build failed, see $log"; }

# 3. Make the zip, with the same paths as in the original plugin
addon=addons/godot-iap
mkdir -p "$package/$addon/bin/ios"
for name in GodotIap SwiftGodotRuntime; do
  built=$build/derived/Build/Products/Release-iphonesimulator/PackageFrameworks/$name.framework
  framework=$package/$addon/bin/ios/$name.framework
  mkdir "$framework"
  cp "$built/$name" "$framework/"
  plutil -convert xml1 -o "$framework/Info.plist" "$built/Info.plist"
done
cp "$release/$addon/LICENSE" "$package/$addon/godot-iap-LICENSE.txt"
cp "$release/$addon/THIRD_PARTY_NOTICES.md" "$package/$addon/THIRD_PARTY_NOTICES.md"
out=$PWD/work/out/godot-iap-iOS-simulator-v$version.zip
rm -f "$out"
(cd "$package" && zip -qr "$out" addons)
echo "Made ${out#"$PWD/"}"
