#!/bin/sh
# Build, sign and publish a release of this fork: scripts/mrmm-release.sh v7.1.25-mrmm.2
# Signs with the "yabai-mrmm" certificate in your keychain, so macOS keeps the permission across upgrades.
set -eu
tag=${1:?usage: $0 <release tag>}
cd "$(dirname "$0")/.."
git diff --quiet HEAD
make clean >/dev/null
make install >/dev/null
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
app="$out/pkg/yabai.app"
mkdir -p "$app/Contents/MacOS"
cp bin/yabai "$app/Contents/MacOS/yabai"
cp assets/mrmm/Info.plist "$app/Contents/Info.plist"
cp assets/mrmm/yabai-mrmm-setup LICENSE.txt "$out/pkg/"
codesign -f -s yabai-mrmm "$app"
codesign --verify --strict "$app"
codesign -d -r- "$app" 2>&1 | grep -q 'certificate leaf'
"$app/Contents/MacOS/yabai" --version
tar -czf "$out/yabai-$tag.tar.gz" -C "$out/pkg" .
(cd "$out" && shasum -a 256 "yabai-$tag.tar.gz" > "yabai-$tag.tar.gz.sha256")
git tag -f "$tag" >/dev/null
git push -q origin "$tag"
gh release create "$tag" "$out"/yabai-"$tag".tar.gz* -R mrmm-labs/yabai --verify-tag --title "$tag" \
  --notes "yabai for macOS 27: space moves (AhsanFazal/yabai) and the window-move patch by @anyrobert (asmvik/yabai#2853). Ships yabai.app, signed with a self-signed certificate. Needs the scripting addition."
cat "$out/yabai-$tag.tar.gz.sha256"
