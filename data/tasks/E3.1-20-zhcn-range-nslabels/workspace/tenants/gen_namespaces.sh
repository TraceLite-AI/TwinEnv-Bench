#!/bin/bash
# teams.csv -> Namespace manifests (stdout). See README.md for the naming rules.
set -eu
csv=${1:?usage: gen_namespaces.sh teams.csv}

ns_name() {
    printf '%s' "$1" | tr 'A-Z _' 'a-z--' | sed -E 's/[^a-z0-9-]+//g; s/-+/-/g; s/^-//; s/-$//' | cut -c1-63
}

first=1
tail -n +2 "$csv" | while IFS=, read -r team cc _; do
    [ -n "$team" ] || continue
    [ $first = 1 ] || echo '---'
    first=0
    cat <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: $(ns_name "$team")
  labels:
    cost-center: "$cc"
  annotations:
    platform.example.com/display-name: "$team"
YAML
done
