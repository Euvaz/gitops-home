#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 || $1 == -* || ${2:---force} != --force ]]; then
    echo "Usage: ${0##*/} NAMESPACE [--force]" >&2
    echo "Show what remains in a stuck namespace. With --force, abandon it and remove the namespace." >&2
    exit 2
fi

namespace=$1
phase=$(kubectl get namespace "$namespace" -o jsonpath='{.status.phase}')
if [[ $phase != Terminating ]]; then
    echo "Namespace $namespace is not terminating." >&2
    exit 1
fi

if ! types=$(kubectl api-resources --namespaced --verbs=list,delete -o name | grep -vx events | paste -sd,) ||
    ! kubectl get "$types" -n "$namespace" --ignore-not-found \
        -o custom-columns=KIND:.kind,NAME:.metadata.name,FINALIZERS:.metadata.finalizers; then
    echo "Some resource types could not be checked, so more objects may remain." >&2
fi

unavailable=$(kubectl get apiservices -o json |
    jq -r '.items[] | select(any(.status.conditions[]?; .type == "Available" and .status != "True")) | .metadata.name')
if [[ -n $unavailable ]]; then
    printf 'These APIs are unavailable, so more objects may remain:\n%s\n' "$unavailable" >&2
fi

if [[ ${2:-} == --force ]]; then
    kubectl get namespace "$namespace" -o json |
        jq 'del(.spec.finalizers[]? | select(. == "kubernetes"))' |
        kubectl replace --raw "/api/v1/namespaces/$namespace/finalize" -f - >/dev/null
    echo "Removed the kubernetes finalizer from namespace $namespace."
fi
