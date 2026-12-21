---
name: cost-estimate
description: Estimate the cost impact of a Terraform change using infracost. Use during planning for changes that add or resize cloud resources.
---

# Terraform Cost Estimate

## Workflow

1. Check infracost is available: `command -v infracost`. If missing, tell the user to run `mise use -g infracost` — do not assume a system install.
2. Confirm an API key is configured without printing it: `[[ -n "${INFRACOST_API_KEY:-}" ]]`, or check that `~/.config/infracost/credentials.yml` exists (do not `cat` it). If neither, tell the user to run `infracost auth login` and stop — don't attempt without it.
3. `infracost breakdown --path <dir>` for the current/proposed cost.
4. For the delta, build a baseline from the base branch: `git worktree add <scratch>/base <base-branch>`, then `infracost breakdown --path <scratch>/base/<dir> --format json --out-file <scratch>/base.json`, then `infracost diff --path <dir> --compare-to <scratch>/base.json`. Remove the worktree when done (`git worktree remove <scratch>/base`).
5. Fold the monthly delta into the plan's Risks section. Call out the raw number; let the user judge whether it's significant — don't editorialize with an arbitrary threshold.

## Rules

- Read-only against cloud cost data — never modifies infrastructure or state.
- Never print the API key.
