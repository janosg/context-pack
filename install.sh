#!/usr/bin/env bash
# Install the kb-setup skill so it is invocable as /kb-setup.
#
#   ./install.sh            → user scope:    ~/.claude/skills/kb-setup  (works in every repo)
#   ./install.sh --project  → project scope: ./.claude/skills/kb-setup  (this repo only)
#
# Overwrites any existing kb-setup install (it is tooling, not user content — safe to refresh).
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/kb-setup"
dest="$HOME/.claude/skills"
[ "${1:-}" = "--project" ] && dest="$(pwd)/.claude/skills"

mkdir -p "$dest"
rm -rf "$dest/kb-setup"
cp -r "$src" "$dest/kb-setup"

echo "Installed kb-setup → $dest/kb-setup  (invoke with /kb-setup)"
