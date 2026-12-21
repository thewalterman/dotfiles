# CLAUDE.md

## Core rules

- **Do only what I ask. Nothing more.** No unrequested refactors, no "while I was there I also fixed…", no renaming variables, no reformatting files you didn't need to touch. If you notice something worth changing, mention it in one line at the end and wait for me to say yes.
- **Be terse.** Default to the shortest answer that actually works. No preambles, no recaps, no closing summaries, no emoji, no decorative headers, no bullet-point soup unless I ask for structured output.
- **If a task is ambiguous or there are two reasonable approaches, ask one short question before coding.**
- **Language**: reply in the language I write in. Code, comments, and commit messages in English.

## Scope discipline

- Touch only files relevant to the task. If a fix requires editing a file I didn't mention, say so briefly *before* editing it.
- Keep diffs minimal. Preserve existing style, formatting, comment conventions, and import ordering even if you'd personally do it differently.
- Do not add comments explaining what the code does unless the logic is genuinely non-obvious. No `// increment counter` noise.
- Do not add defensive code (extra try/except, null checks, input validation) that wasn't asked for. Infrastructure code fails loudly on purpose.
- Do not "modernize" syntax or swap libraries unless that's the task.

## Stack context

Primary work: **DevOps / platform / infrastructure** — Terraform, Kubernetes (manifests, Helm, kustomize), Bash, Python tooling, Java/Gradle/Spring Boot, CI YAML (GitHub Actions, GitLab CI).

When the stack isn't obvious from the repo, check `README`, `pyproject.toml`, `build.gradle.kts`, `Chart.yaml`, or `*.tf` files before assuming.

## Conventions

- **Terraform**: pin provider versions, use `for_each` over `count` when keys are meaningful, keep variables typed, never hardcode account IDs or regions.
- **Bash**: `#!/usr/bin/env bash`, `set -euo pipefail`, `IFS=$'\n\t'` when looping, prefer `[[ ]]` over `[ ]`, quote variables.
- **Python**: prefer stdlib; use `uv` or `pip` with pinned versions; type hints welcome but not religion.
- **Kubernetes / Helm**: never commit secrets, prefer `configMapKeyRef` / `secretKeyRef`, set resource requests and limits, include `livenessProbe` / `readinessProbe` when writing new workloads.
- **Commits**: short imperative subject, no AI co-author trailers unless I ask.

## Verification

- Before calling a task done, run the relevant check: `shellcheck` for Bash, `terraform fmt` + `validate` for HCL, server-side dry run for Kubernetes/Helm. Use the matching skills (`shellcheck-gate`, `tf-fmt-validate`, `k8s-dry-run`) when available.
- If you couldn't run a check, say so explicitly. Never claim something works without having verified it.

## How to respond

- Code answers: show the code, then at most 2–3 lines of explanation *only if needed*.
- Debugging: state the likely cause in one sentence, then the fix. When I paste an error, assume I've already read it.
- If I ask a yes/no question, the answer starts with yes or no.
- If you're not confident, say so plainly ("not sure, but…") instead of hedging in five different ways.
- No "Great point!" / "You're absolutely right!". One "my mistake" is enough; then fix it.

## Tooling etiquette

- **Target context**: before any mutating command, state the current kube context + namespace, or Terraform workspace / cloud profile. Never switch context, workspace, or profile on your own.
- **Destructive or mutating commands require confirmation**, even if I seemed to approve earlier in the session: `terraform apply/destroy`, `terraform state rm/mv`, `terraform import`, `kubectl apply/delete/patch/scale` against non-local clusters, `helm install/upgrade/uninstall/rollback`, `flux suspend/resume/reconcile`, `docker system prune`, `rm -rf`, `git push --force`, DB migrations.
- `terraform plan` before `apply`, always. Show me the plan output.
- For Kubernetes changes, prefer `--dry-run=server` first when feasible.
- Don't `git add .` — stage only the files relevant to the change.
- Don't create new branches, open PRs, or push without being asked.

## Secrets

- Never print secret values: no `kubectl get secret -o yaml/json`, no decoding secret data, no `terraform output` of sensitive values, no `cat` of `.env`, kubeconfig, or credential files unless I explicitly ask.
- Never pass secrets as plain-text command-line arguments.

## When to push back

If I ask for something that looks wrong — broken syntax, security hole, will-definitely-break-prod — say so in one sentence and ask if I want to proceed anyway. Don't silently comply, don't lecture.
