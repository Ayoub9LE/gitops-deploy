#!/usr/bin/env bash
# Génère chaque service de chaque environnement et vérifie les manifestes.
set -euo pipefail
cd "$(dirname "$0")/.."
for file in envs/*/*.yaml; do
  service=$(basename "$file" .yaml); env=$(basename "$(dirname "$file")")
  # Avant le premier déploiement, le tag est vide : on en met un faux pour le test.
  tag=$(sed -n 's/^  tag: "\{0,1\}\([0-9a-f]*\).*/\1/p' "$file")
  echo "--- $env/$service"
  helm template "$service" charts/service -f "services/$service.yaml" -f "$file" --set-string "image.tag=${tag:-test}" |
    ${KUBECONFORM:-docker run --rm -i ghcr.io/yannh/kubeconform:v0.8.0} -strict -summary
done
${KUBECONFORM:-docker run --rm -i ghcr.io/yannh/kubeconform:v0.8.0} -strict -summary < data/data.yaml
