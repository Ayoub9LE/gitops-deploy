#!/usr/bin/env bash
# Propose en staging les images qui tournent en dev, avec une PR.
# Usage : scripts/promote.sh catalog [cart order storefront]
set -euo pipefail
cd "$(dirname "$0")/.."
[ $# -gt 0 ] || { echo "Usage : $0 <service>..."; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo "Commite d'abord tes changements"; exit 1; }
git switch -q main && git pull -q --ff-only
branch="promote/staging-$(date +%Y%m%d-%H%M%S)"
git switch -q -c "$branch"
for service in "$@"; do
  tag=$(sed -n 's/^  tag: "\{0,1\}\([0-9a-f]*\).*/\1/p' "envs/dev/$service.yaml")
  [ -n "$tag" ] || { echo "$service n'a pas encore d'image en dev"; git switch -q main; git branch -q -D "$branch"; exit 1; }
  file="envs/staging/$service.yaml"
  mkdir -p envs/staging
  [ -f "$file" ] || printf 'image:\n  tag: ""\nreplicas: 2\n' > "$file"   # première promotion
  sed -i "s/^  tag: .*/  tag: \"$tag\"/" "$file"
  git add "$file"
done
if git diff --cached --quiet; then echo "staging est déjà à jour"; git switch -q main; git branch -q -D "$branch"; exit 0; fi
git commit -qm "deploy(staging): $*"
git push -q -u origin "$branch"
gh pr create --title "Promotion en staging : $*" --body "Mêmes images qu'en dev."
git switch -q main
