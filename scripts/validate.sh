#!/usr/bin/env bash
set -euo pipefail

echo "[1/4] Checking shell script syntax..."
for f in scripts/*.sh; do bash -n "$f"; done
echo "  [OK] Shell syntax valid."

echo "[2/4] Validating Prometheus & Alertmanager configs with promtool / amtool..."
if command -v docker > /dev/null 2>&1; then
  docker run --rm -v "$PWD/prometheus:/etc/prometheus" --entrypoint promtool prom/prometheus:latest check config /etc/prometheus/prometheus.yml
  docker run --rm -v "$PWD/prometheus:/etc/prometheus" --entrypoint promtool prom/prometheus:latest check rules /etc/prometheus/alertrules.yml
  docker run --rm -v "$PWD/alertmanager:/etc/alertmanager" --entrypoint amtool prom/alertmanager:latest check-config /etc/alertmanager/alertmanager.yml
  echo "  [OK] promtool and amtool checks passed."
else
  echo "  [SKIP] Docker not available for ephemeral promtool/amtool checks."
fi

echo "[3/4] Checking Kustomize overlays (if populated)..."
for env in dev qa perf uat pre-prod prod; do
  if [[ -s "k8s/overlays/${env}/kustomization.yaml" ]]; then
    kubectl kustomize "k8s/overlays/${env}" > /dev/null
    echo "  [OK] k8s/overlays/${env}"
  else
    echo "  [SKIP] k8s/overlays/${env} is empty (populate in Generation 4)"
  fi
done

echo "[4/4] Checking Terraform syntax (Method 1)..."
if command -v terraform > /dev/null 2>&1; then
  terraform -chdir=terraform/method1-local-kind validate > /dev/null && echo "  [OK] terraform/method1-local-kind valid."
else
  echo "  [SKIP] terraform CLI not installed."
fi
