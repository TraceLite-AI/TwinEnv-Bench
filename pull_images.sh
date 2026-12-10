#!/usr/bin/env bash
set -euo pipefail

# Pull all 7 prebuilt TwinEnv-Bench v2.0 base/sidecar images from GitHub Container Registry
# and tag them to the canonical local image names expected by run.py and Harbor.
IMAGE_REPO="${TWINENV_IMAGE_REPO:-ghcr.io/tracelite-ai/twinenv-bench}"
TAG="${TWINENV_IMAGE_TAG:-v2.0}"

IMAGES=(
  "${IMAGE_REPO}:base-${TAG}|envbench-base:1"
  "${IMAGE_REPO}:tlsbx-py3.12-${TAG}|tlsbx:py3.12"
  "${IMAGE_REPO}:tlsbx-py3.8-${TAG}|tlsbx:py3.8"
  "${IMAGE_REPO}:tlsbx-py3.14-${TAG}|tlsbx:py3.14"
  "${IMAGE_REPO}:web-py3.12-${TAG}|tlsbx-web:py3.12"
  "${IMAGE_REPO}:supp-${TAG}|aea-supp-workspace:revised-20261112"
  "${IMAGE_REPO}:mitm-${TAG}|tlsbx-mitm:1"
)

for entry in "${IMAGES[@]}"; do
  remote="${entry%%|*}"
  local_tag="${entry##*|}"
  echo "==> Pulling ${remote} -> ${local_tag}"
  docker pull "${remote}"
  docker tag "${remote}" "${local_tag}"
done

echo "All 7 prebuilt TwinEnv-Bench v2.0 images pulled and tagged successfully."
