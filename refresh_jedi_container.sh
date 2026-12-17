#!/bin/bash
# Refresh the jedi-dev image with the latest weekly i-jedi build of the JEDI libraries.
# Run from WSL (NOT THE CONTAINER). Your code and the container's home volume are kept.
set -euo pipefail

if [ "$(hostname)" = "jedi-dev" ]; then
  echo "Error: run this from WSL, not inside the jedi-dev container. Type 'exit' first." >&2
  exit 1
fi

# The Dockerfile sits next to this script in the jedi_container_tools clone
DOCKER_DIR="${JEDI_DOCKER_DIR:-$(dirname "$(readlink -f "$0")")}"

# Pull the latest base image and rebuild jedi-dev on top of it
docker pull ghcr.io/noaa-emc/i-jedi:latest
docker build -t jedi-dev \
  --build-arg USERNAME="$(id -un)" \
  --build-arg UID="$(id -u)" \
  --build-arg GID="$(id -g)" \
  "$DOCKER_DIR"

# Replace the running container; the next jdock creates it from the new image
jedi-dev.sh --reset
docker image prune -f >/dev/null

echo
echo "Done. Base image built: $(docker image inspect ghcr.io/noaa-emc/i-jedi:latest --format '{{.Created}}')"
echo "Next: run jdock, then delete and reconfigure any --fast build directories."
