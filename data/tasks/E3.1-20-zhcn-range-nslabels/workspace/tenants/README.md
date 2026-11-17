# Team namespaces

Every team in the HR export gets a Kubernetes namespace. The nightly reconcile job runs

    bash /workspace/tenants/gen_namespaces.sh teams.csv > namespaces.yaml
    kubectl apply -f namespaces.yaml

`teams.csv` (UTF-8): `team,cost_center[,...]` - `team` is the display name from HR.

Namespace name rules (they must not change, existing namespaces are matched by name):

* lower-case ASCII letters only; spaces and underscores become `-`
* every other character that is not `a-z`, `0-9` or `-` is dropped (accents are simply
  removed: "Équipe Données" -> `quipe-donnes`; that is what the existing namespaces are called)
* runs of `-` collapse to one, no leading/trailing `-`, at most 63 characters
  (an RFC 1123 label, otherwise `kubectl apply` refuses the whole file)

The display name and cost center are kept as labels/annotations, see the generated YAML.
`sample/teams.csv` is a small example export.
