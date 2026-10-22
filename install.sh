#!/bin/sh
set -e

dir=$(mktemp -d)
git clone --depth 1 https://github.com/cqley/butterfly "$dir"

mkdir -p "$HOME/.config"
for f in "$HOME/.config/quickshell"/settings.json*; do
    if [ -f "$f" ]; then cp "$f" "$dir/quickshell/"; fi
done
rm -rf "$HOME/.config/quickshell"
cp -r "$dir/quickshell" "$HOME/.config/quickshell"
rm -rf "$dir"

echo "butterfly installed to $HOME/.config/quickshell"
