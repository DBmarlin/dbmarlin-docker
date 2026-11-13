#!/bin/bash
set -euo pipefail

if [ $# -eq 0 ]; then
  echo "Usage: $0 <version>"
  exit 1
fi

version=$1

(cd docker/agent-docker/ && ./build.sh "$version")
(cd docker/agent-docker/ && ./push.sh "$version")

(cd docker/server-docker/ && ./build.sh "$version")
(cd docker/server-docker/ && ./push.sh "$version")

# Only after the images are pushed, so the overlays never reference a tag that doesn't exist
./update-k8s-image-tag.sh "$version"
echo "Review and commit the updated k8s/server-k8s overlays"
