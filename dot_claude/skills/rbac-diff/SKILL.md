---
name: rbac-diff
description: Compare Kubernetes RBAC (Role/ClusterRole/RoleBinding/ClusterRoleBinding) before and after a change to catch permission escalation. Use during security review of manifests or Helm charts that touch RBAC.
---

# RBAC Diff

## Workflow

1. State the current kube context and namespace.
2. Render the proposed state: `helm template <release> <chart> --namespace <ns>`, `kubectl kustomize <dir>`, or the edited manifests directly. Keep only RBAC kinds (`Role`, `ClusterRole`, `RoleBinding`, `ClusterRoleBinding`), e.g. with `yq 'select(.kind | test("^(Cluster)?Role(Binding)?$"))'` if available.
3. Diff against live: `<rendered> | kubectl diff -f -` (exit 1 means differences, >1 means error). Focus on `rules[].verbs`, `resources`, `apiGroups`, and binding `subjects` / `roleRef`.
4. Flag:
   - any new wildcard (`*`) in verbs, resources, or apiGroups;
   - `escalate`, `bind`, `impersonate` verbs;
   - `create` on `serviceaccounts/token`, any access to `pods/exec` or `pods/attach`;
   - `get`/`list`/`watch` on `secrets`;
   - bindings to `cluster-admin`, `admin`, or `edit`;
   - `aggregationRule` on new ClusterRoles;
   - any verb/resource addition not explained by the stated task;
   - any `ClusterRole`/`ClusterRoleBinding` used where a namespaced `Role`/`RoleBinding` would suffice.
5. Report findings in the Security Reviewer's `[SEVERITY]` format.

## Rules

- Report only — do not modify the RBAC objects.
- If no live cluster is reachable, diff against the previous version of the manifest in git history instead and say so.
