#!/bin/bash
# Copies windows/bin/* into <Windows home>\bin. Stow can't do this: a WSL
# symlink on C: is unreadable from Windows, and the target would still be a
# \\wsl.localhost path. Re-run after editing a script; copies are overwritten.
set -e
src="$(dirname "$(readlink -f "$0")")/bin"
win_home=$(wslpath "$(cd /mnt/c && cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")
dest="$win_home/bin"

mkdir -p "$dest"
for f in "$src"/*; do
	cp -f "$f" "$dest/"
	echo "copied $(basename "$f") -> $dest/"
done
