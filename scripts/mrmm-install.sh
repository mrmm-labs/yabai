#!/bin/sh
# Install a release of this fork in place of the Homebrew binary.
# Back to Homebrew: yabai --stop-service; rm "$(brew --prefix)/bin/yabai"; brew unpin yabai; brew link yabai
#   then update the hash in /etc/sudoers.d/yabai, sudo yabai --load-sa, yabai --start-service.
set -eu
tag=${1:?usage: $0 <release tag>}
dest="$(brew --prefix)/bin/yabai"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
gh release download "$tag" -R mrmm-labs/yabai
shasum -a 256 -c ./*.sha256
tar -xzf ./*.tar.gz
./yabai --version

sudo -v
printf '%s ALL=(root) NOPASSWD: sha256:%s %s --load-sa\n' "$(id -un)" "$(shasum -a 256 yabai | cut -d' ' -f1)" "$dest" > sudoers
sudo visudo -cf sudoers

"$dest" --stop-service || true
brew unlink yabai
brew pin yabai
install -m 755 yabai "$dest"
sudo install -m 440 -o root -g wheel sudoers /etc/sudoers.d/yabai
sudo "$dest" --load-sa
"$dest" --start-service

echo "Now: System Settings > Privacy & Security > Accessibility: remove yabai, add $dest"
echo "Then: yabai --restart-service"
