#!/usr/bin/env bash
# Déploiement sur le VPS : récupère le code, reconstruit l'image et relance. Idempotent.
# Usage (sur le VPS) :  git clone <dépôt> juru && cd juru && cp deploy/.env.example deploy/.env && nano deploy/.env && ./deploy/deploy.sh
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f deploy/.env ] || { echo "Créez deploy/.env (modèle : deploy/.env.example)"; exit 1; }
set -a; . deploy/.env; set +a
: "${DOMAIN:?DOMAIN manquant}" "${NEXT_PUBLIC_SUPABASE_URL:?NEXT_PUBLIC_SUPABASE_URL manquant}" "${NEXT_PUBLIC_SUPABASE_ANON_KEY:?NEXT_PUBLIC_SUPABASE_ANON_KEY manquant}"
git pull --ff-only 2>/dev/null || true
docker compose -f deploy/docker-compose.yml --env-file deploy/.env up -d --build
docker compose -f deploy/docker-compose.yml ps
echo "OK → https://$DOMAIN (le certificat HTTPS peut prendre une minute ; le DNS de $DOMAIN doit pointer vers ce serveur)"
