#!/usr/bin/env bash
# Crée les namespaces et les mots de passe de dev et staging, directement dans le cluster.
# Rien n'est écrit dans Git. Relancer le script ne change pas un mot de passe existant.
set -euo pipefail
for env in dev staging; do
  kubectl create namespace "$env" --dry-run=client -o yaml | kubectl apply -f -
  if kubectl -n "$env" get secret postgres >/dev/null 2>&1; then
    echo "$env : secrets déjà créés"; continue
  fi
  admin=$(openssl rand -hex 16); catalog=$(openssl rand -hex 16); order=$(openssl rand -hex 16)
  kubectl -n "$env" create secret generic db-catalog \
    --from-literal=DATABASE_URL="postgresql://catalog:$catalog@postgres:5432/catalog"
  kubectl -n "$env" create secret generic db-order \
    --from-literal=DATABASE_URL="postgresql://orders:$order@postgres:5432/orders"
  kubectl -n "$env" create secret generic postgres \
    --from-literal=POSTGRES_PASSWORD="$admin" \
    --from-literal=CATALOG_PASSWORD="$catalog" --from-literal=ORDER_PASSWORD="$order"
done
