#!/usr/bin/env bash
# Install the context-pack-setup skill so it is invocable as /context-pack-setup.
#
#   ./install.sh            → user scope:    ~/.claude/skills/context-pack-setup  (works in every repo)
#   ./install.sh --project  → project scope: ./.claude/skills/context-pack-setup  (this repo only)
#
# Overwrites any existing context-pack-setup install (it is tooling, not user content — safe to refresh).
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/context-pack-setup"
dest="$HOME/.claude/skills"
[ "${1:-}" = "--project" ] && dest="$(pwd)/.claude/skills"

mkdir -p "$dest"
rm -rf "$dest/context-pack-setup"
cp -r "$src" "$dest/context-pack-setup"

echo "Installed context-pack-setup → $dest/context-pack-setup  (invoke with /context-pack-setup)"
