#!/bin/bash
set -euo pipefail

# Point the pinned server image tag in the Kubernetes overlays at a release version.
# The dev overlay (local registry, latest) is deliberately left alone.

if [ $# -eq 0 ]; then
  echo "Usage: $0 <version>"
  exit 1
fi

version=$1

if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Not updating Kubernetes overlays: '$version' is not a release version (X.Y.Z)"
  exit 0
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for file in "$root"/k8s/server-k8s/k8s/overlays/stateful-*/kustomization.yaml; do
  sed -i.bak -E "s/^([[:space:]]*newTag: )[0-9]+\.[0-9]+\.[0-9]+/\1${version}/" "$file"
  rm -f "$file.bak"
  if ! grep -q "newTag: ${version}" "$file"; then
    echo "Failed to set newTag to ${version} in $file"
    exit 1
  fi
  echo "Set server image tag to ${version} in ${file#"$root"/}"
done
