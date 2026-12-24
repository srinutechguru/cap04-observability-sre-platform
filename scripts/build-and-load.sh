#!/usr/bin/env bash
set -euo pipefail

TAG="${1:-v1.0.0}"
CLUSTER="${KIND_CLUSTER:-cka}"
IMAGE="srinutechguru/cap04-prom-config:${TAG}"

echo "[1/2] Building custom Prometheus config image ${IMAGE}..."
docker build -t "${IMAGE}" -t "srinutechguru/cap04-prom-config:latest" ./prometheus

echo "[2/2] Loading image into KinD cluster '${CLUSTER}'..."
kind load docker-image "${IMAGE}" --name "${CLUSTER}"
kind load docker-image "srinutechguru/cap04-prom-config:latest" --name "${CLUSTER}"

echo "[OK] Built and loaded ${IMAGE} into KinD cluster '${CLUSTER}'."
