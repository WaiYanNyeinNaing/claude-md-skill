#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Installer for the 'claude-md' Claude Code skill.
#
# Copies the skill from this repository into a Claude Code skills directory.
# (For the plugin-marketplace install method, see the README instead.)
#
#   Default (global, available in every project):
#     ./install.sh
#
#   Project-local (only this repo, shareable with your team):
#     ./install.sh .claude/skills
#
#   Custom location:
#     ./install.sh /path/to/skills
# ---------------------------------------------------------------------------

# Resolve the directory this script lives in, so it works from anywhere.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/skills/claude-md"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "Error: could not find the skill at $SRC" >&2
  echo "Run this script from inside a clone of the claude-md-skill repository." >&2
  exit 1
fi

SKILLS_DIR="${1:-$HOME/.claude/skills}"
DEST="$SKILLS_DIR/claude-md"

echo "Installing 'claude-md' skill into: $DEST"
mkdir -p "$SKILLS_DIR"
rm -rf "$DEST"
cp -R "$SRC" "$DEST"
chmod +x "$DEST/assets/init.sh"

echo ""
echo "Installed. Files:"
find "$DEST" -type f | sort | sed 's/^/    /'
echo ""
echo "Start a new Claude Code session and it will discover the skill by its name + description."
echo "Try:  audit my CLAUDE.md   |   set up Claude Code for a long-running agent project"
