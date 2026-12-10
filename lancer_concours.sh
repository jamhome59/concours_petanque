#!/usr/bin/env bash
# Démarrage 1 clic Linux / macOS (DAT §7). Installe et compile au premier lancement.
set -e
cd "$(dirname "$0")"
export PORT="${PORT:-3000}"

mkdir -p data/backups
# Installation AVEC les dépendances de développement (Tailwind, TypeScript, CLI Prisma)
# nécessaires à la compilation. NODE_ENV ne doit pas être défini à ce stade.
if [ ! -d node_modules/tailwindcss ]; then npm ci --include=dev; fi
# Passage en production seulement après l'installation : sinon npm omet les devDependencies.
export NODE_ENV=production
if [ ! -f .next/BUILD_ID ]; then npm run build; fi
npx prisma db push --skip-generate >/dev/null

( sleep 3; if command -v xdg-open >/dev/null; then xdg-open "http://localhost:$PORT"; elif command -v open >/dev/null; then open "http://localhost:$PORT"; fi ) &
node server.mjs
