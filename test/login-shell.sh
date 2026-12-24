#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"

# Stand in for the package and record chsh without touching the account.
mkdir "$tmp/shell"
cp -r templates "$tmp/"
sed 's|/usr/share/omarchy-zsh|$HOME|g' bin/omarchy-setup-zsh > "$tmp/setup"
getent() { echo "user:x:1000:1000::/home/user:/usr/bin/bash"; }
chsh() { echo "$@" > "$HOME/change"; }
export -f getent chsh

# A missing inputrc makes the last copy fail.
if bash "$tmp/setup"; then exit 1; fi
[[ ! -e $tmp/change ]]

touch "$tmp/shell/inputrc"
bash "$tmp/setup"
[[ $(<"$tmp/change") == "-s $(command -v zsh)" ]]
