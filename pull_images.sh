#!/usr/bin/env bash
set -euo pipefail

# Pull all 7 prebuilt TwinEnv-Bench v2.0 base/sidecar images from GitHub Container Registry
# and tag them to the canonical local image names expected by run.py and Harbor.
REGISTRY="${TWINENV_REGISTRY:-ghcr.io/tracelite-ai}"
TAG="${TWINENV_IMAGE_TAG:-v2.0}"

IMAGES=(
  "${REGISTRY}/twinenv-base:${TAG}|envbench-base:1"
  "${REGISTRY}/twinenv-tlsbx:py3.12-${TAG}|tlsbx:py3.12"
  "${REGISTRY}/twinenv-tlsbx:py3.8-${TAG}|tlsbx:py3.8"
  "${REGISTRY}/twinenv-tlsbx:py3.14-${TAG}|tlsbx:py3.14"
  "${REGISTRY}/twinenv-web:py3.12-${TAG}|tlsbx-web:py3.12"
  "${REGISTRY}/twinenv-supp:${TAG}|aea-supp-workspace:revised-20261112"
  "${REGISTRY}/twinenv-mitm:${TAG}|tlsbx-mitm:1"
)

for entry in "${IMAGES[@]}"; do
  remote="${entry%%|*}"
  local_tag="${entry##*|}"
  echo "==> Pulling ${remote} -> ${local_tag}"
  docker pull "${remote}"
  docker tag "${remote}" "${local_tag}"
done

echo "All 7 prebuilt TwinEnv-Bench v2.0 images pulled and tagged successfully."
