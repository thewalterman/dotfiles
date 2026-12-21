---
name: provider-docs-lookup
description: Fetch current documentation for a Terraform provider resource, Kubernetes API object, or Helm chart values schema. Use whenever unsure about exact argument names, defaults, or version-specific behavior instead of relying on training data.
---

# Provider / API Docs Lookup

## Workflow

1. Identify the exact target and version in use: Terraform provider version from `.terraform.lock.hcl` (the `required_providers` constraint is only a range); Kubernetes server version from `kubectl version` plus the manifest's `apiVersion`; chart version from `Chart.lock`/`Chart.yaml`.
2. Terraform: the registry website is JS-rendered and does not fetch. Get the provider's source repo from `https://registry.terraform.io/v1/providers/<namespace>/<provider>/<version>` (`source` field), then fetch the raw doc at the matching tag — `website/docs/r/<resource>.html.markdown` or `docs/resources/<resource>.md` depending on the provider.
3. Kubernetes: prefer `kubectl explain <kind>.<field>` (add `--recursive` for structure) — it matches the live cluster's version and installed CRDs. If no cluster is reachable, WebFetch the API reference for that version (`https://kubernetes.io/docs/reference/generated/kubernetes-api/<version>/`).
4. Helm: `helm show values <repo>/<chart> --version <version>`, or fetch `values.yaml` / README from the chart's source repo at the pinned version — not `latest`.
5. Summarize only the fields relevant to the current task. Cite the exact URL or command and the version so the answer is traceable.

## Rules

- Never answer from memory when a pinned version is available to check — provider/API behavior changes across versions.
- If the installed/pinned version can't be determined, ask rather than assuming `latest`.
