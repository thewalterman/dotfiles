---
name: k8s-dry-run
description: Validate Kubernetes manifests, kustomize overlays, or Helm charts with a server-side dry run before considering the change complete. Use after writing or editing any Kubernetes YAML, kustomization, or Helm template.
---

# Kubernetes Dry Run

## Workflow

1. State the current context and namespace before running anything: `kubectl config current-context` and `kubectl config view --minify -o jsonpath='{..namespace}'`.
2. Determine what changed: raw manifest(s), a kustomize overlay, or a Helm chart/template.
3. For a Helm chart: `helm template <release> <chart> --namespace <ns> [-f values.yaml] | kubectl apply --dry-run=server -n <ns> -f -`.
4. For a kustomize overlay: `kubectl apply -k <dir> --dry-run=server`.
5. For raw manifests: `kubectl apply --dry-run=server -f <file-or-dir>`.
6. Server-side dry run requires a reachable cluster via `$KUBECONFIG`. If none is configured or reachable, fall back to `--dry-run=client` (and `helm template --kube-version <version>`) and explicitly say server-side (schema/admission) validation was skipped.
7. Report any schema errors, missing CRDs, or admission webhook rejections. Fix the manifest and re-run.

## Rules

- Never drop `--dry-run` and apply for real from this skill.
- Never switch kube-context — use whatever `$KUBECONFIG` / current context is already set.
