#!/bin/bash
# Builds the arm64 simulator library of one plugin, and adds it to the xcframeworks from the original plugin.
# The device library does not change. Runs on a Mac with Xcode.
#   ./build.sh SharePlugin 6.0
# The result is work/out/<name>-iOS-simulator-v<version>.zip
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "error: $*" >&2; exit 1; }
[ $# = 2 ] || fail "usage: ./build.sh <name> <version>"
name=$1 version=$2

line=$(awk -v n="$name" -v v="$version" '$1 == n && $2 == v' plugins.txt)
[ -n "$line" ] || fail "$name $version is not in plugins.txt"
read -r _ _ _ repo commit release_sha <<< "$line"

work=$PWD/work/$name-$version
src=$work/src release=$work/release build=$work/build package=$work/package
mkdir -p work/downloads work/out
rm -rf "$work"
mkdir -p "$src" "$release" "$build"

# download <url> <file> <sha256>
download() {
  [ -f "$2" ] || { curl -fsSL --retry 3 -o "$2.part" "$1" && mv "$2.part" "$2"; } || fail "could not download $1"
  echo "$3  $2" | shasum -a 256 -c - > /dev/null || { rm -f "$2"; fail "wrong checksum: $1"; }
}

# 1. The original plugin and its source code
zip=work/downloads/$name-iOS-v$version.zip
download "https://github.com/$repo/releases/download/v$version/$name-iOS-v$version.zip" "$zip" "$release_sha"
unzip -q "$zip" -d "$release"
# ios/plugins, or ios/plugins/<name> in newer versions. Our zip must use the same folder.
folder=$(cd "$release/res" && dirname "$(find ios/plugins -name "$name.release.xcframework")")
[ "$folder" != . ] || fail "no $name.release.xcframework in the original zip"
mkdir -p "$package/$folder"
git -C "$src" init -q
git -C "$src" fetch -q --depth 1 "https://github.com/$repo.git" "$commit"
git -C "$src" checkout -q FETCH_HEAD

# 2. The Godot headers for the version in the settings of the plugin
setting() { cat "$src"/common/config/*.properties "$src/ios/config/ios.properties" | sed -n "s/^$1=//p" | head -1; }
godot=$(setting godotVersion)-$(setting godotReleaseType)
module=$(setting pluginModuleName)
swift=$(setting swift_version)
headers_sha=$(awk -v g="$godot" '$1 == g { print $2 }' godot-headers.txt)
[ -n "$headers_sha" ] || fail "Godot $godot is not in godot-headers.txt"
zip=work/downloads/godot-headers-$godot.zip
download "https://github.com/godot-mobile-plugins/godot-headers/releases/download/$godot/godot-headers-$godot.zip" "$zip" "$headers_sha"
mkdir "$work/godot"
unzip -q "$zip" -d "$work/godot"

# The objects made from the plugin's own source. The library can also have objects from Swift packages.
# Those must not stay in it, because Xcode adds the packages to the game.
own_objects=$(
  find "$src/ios/src" -name '*.mm' -o -name '*.m' -o -name '*.cpp' -o -name '*.swift' | sed -E 's#.*/##; s#\.[a-z]+$#.o#'
  echo "${module}_plugin.o"
)

for variant in release debug; do
  # 3. Build the simulator library. EFFECTIVE_PLATFORM_NAME is for Macs with no simulators for this Xcode, such as
  # GitHub's. Xcode then chooses Mac Catalyst, and looks for the Swift packages in the wrong folder.
  flags=()
  [ $variant = release ] || flags=('GCC_PREPROCESSOR_DEFINITIONS=$(inherited) DEBUG_ENABLED=1')
  log=$build/$variant.log
  echo "Building $name $version, $variant"
  xcodebuild archive -project "$src/ios/plugin.xcodeproj" -scheme "${module}_plugin" -sdk iphonesimulator \
    -archivePath "$build/$variant.xcarchive" -derivedDataPath "$build/derived" \
    ARCHS=arm64 SKIP_INSTALL=NO EFFECTIVE_PLATFORM_NAME=-iphonesimulator GODOT_DIR="$work/godot" SWIFT_VERSION="$swift" ${flags[@]+"${flags[@]}"} \
    > "$log" 2>&1 || { grep -E '(error|xcodebuild): ' "$log" | sort -u | cut -c1-500 >&2 || true; fail "the $variant build failed, see $log"; }
  mkdir "$build/$variant"
  library=$build/$variant/$name.a
  mv "$build/$variant.xcarchive/Products/usr/local/lib/lib${module}_plugin.a" "$library"
  xcrun ar -t "$library" > "$build/$variant.objects"
  while read -r object; do
    [[ $object == *.o ]] || continue
    grep -qxF "$object" <<< "$own_objects" || xcrun ar -d "$library" "$object"
  done < "$build/$variant.objects"

  # 4. Put the original device library and our simulator library in one xcframework
  xcodebuild -create-xcframework \
    -library "$release/res/$folder/$name.$variant.xcframework/ios-arm64/$name.a" -library "$library" \
    -output "$package/$folder/$name.$variant.xcframework" > /dev/null
done

# 5. Make the zip
cp "$src/LICENSE" "$package/$folder/$name-LICENSE.txt"
out=$PWD/work/out/$name-iOS-simulator-v$version.zip
rm -f "$out"
(cd "$package" && zip -qr "$out" ios)
echo "Made ${out#"$PWD/"}"
