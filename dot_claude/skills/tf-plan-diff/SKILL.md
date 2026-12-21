---
name: tf-plan-diff
description: Run terraform plan and summarize the diff (adds/changes/replaces/destroys) as input for a plan or review. Use before any terraform apply, or when assessing the blast radius of a proposed change.
---

# Terraform Plan Diff

## Workflow

1. State the current workspace (`terraform workspace show`) and confirm with the user before running `terraform init`/`plan` against a real backend — it can touch remote state locking.
2. `terraform init -input=false` if `.terraform/` doesn't exist.
3. `terraform plan -out=tfplan -input=false`. For the human-readable view use `terraform show -no-color tfplan` (masks sensitive values). For structured data extract only addresses and actions: `terraform show -json tfplan | jq -r '.resource_changes[] | select(.change.actions != ["no-op"]) | "\(.change.actions | join(",")) \(.address)"'`.
4. Summarize by action: N to add, N to change, N to replace, N to destroy. A replace is `delete,create` or `create,delete` — it destroys the existing resource. List every destroy and every replace explicitly by resource address — these are the ones that need a human look.
5. If plan fails on missing credentials/vars, report exactly what's missing — don't guess values.

## Rules

- Never run `terraform apply` from this skill.
- Never dump the full `terraform show -json` output — it contains sensitive values in plaintext.
- Always show the plan output (or its summary) to the user before they apply — per project convention, plan always precedes apply.
- Delete the local `tfplan` file when done unless the user wants to apply it — it also contains sensitive values.
