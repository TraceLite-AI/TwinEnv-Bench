#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Tip: For instant setup without local Docker builds, run `bash pull_images.sh`
# to pull the official prebuilt images from ghcr.io/tracelite-ai/twinenv-*.

docker build -t envbench-base:1 runtime/old/image
for version in 3.12 3.8 3.14; do
  docker build --build-arg "PY=$version" -t "tlsbx:py$version" runtime/new/sandbox
done
docker build -f runtime/new/sandbox/Dockerfile.web -t tlsbx-web:py3.12 runtime/new/sandbox
docker build -f runtime/new/sandbox/Dockerfile.mitm -t tlsbx-mitm:1 runtime/new/sandbox
docker build -t aea-supp-workspace:revised-20261112 supplement
