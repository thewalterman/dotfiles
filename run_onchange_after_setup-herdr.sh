#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

plugins=(
  "ChmaraX/herdr-nvim"
)

mise install herdr

installed="$(mise exec -- herdr plugin list)"

for repo in "${plugins[@]}"; do
  if [[ "$installed" != *"github:${repo}@"* ]]; then
    mise exec -- herdr plugin install "$repo"
  fi
done

mise exec -- herdr integration install claude

mkdir -p "$HOME/.claude/skills/herdr"
mise exec -- herdr --skill > "$HOME/.claude/skills/herdr/SKILL.md"
