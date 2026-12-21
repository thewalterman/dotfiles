#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

mise exec -- herdr integration install claude

mkdir -p "$HOME/.claude/skills/herdr"
mise exec -- herdr --skill > "$HOME/.claude/skills/herdr/SKILL.md"
