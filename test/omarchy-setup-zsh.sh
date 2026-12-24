#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
export HOME="$tmp"
trap 'rm -rf "$tmp"' EXIT

# Supply the files normally installed by the package and run setup twice in the same second.
mkdir "$HOME/shell"
cp -r templates "$HOME/"
echo 'set editing-mode emacs' > "$HOME/shell/inputrc"
sed 's|/usr/share/omarchy-zsh|$HOME|g' bin/omarchy-setup-zsh > "$HOME/setup"
date() { echo 20261224-120000; }
export -f date

echo 'set editing-mode vi' > "$HOME/.inputrc"
bash "$HOME/setup"
cmp "$HOME/shell/inputrc" "$HOME/.inputrc"
bash "$HOME/setup"
grep -Fxq 'set editing-mode vi' "$HOME"/.inputrc.backup-*
