#!/usr/bin/env bash
# Usage: ./deploy.sh [backend|frontend|all]   (default: all)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-all}"
BRANCH="main"

log() { echo -e "\n\033[1;32m==> $*\033[0m"; }

log "Pulling latest code ($BRANCH)"
cd "$ROOT"
git fetch origin "$BRANCH"
git pull --ff-only origin "$BRANCH"

deploy_backend() {
  log "Backend: composer install"
  cd "$ROOT/backend"
  composer install --no-dev --optimize-autoloader --no-interaction

  log "Backend: migrate"
  php artisan migrate --force

  log "Backend: clear & rebuild caches"
  php artisan optimize:clear
  php artisan config:cache
  php artisan route:cache
  php artisan view:cache

  if grep -q '"build"' package.json && [ -d node_modules ]; then
    log "Backend: build assets"
    npm run build || true
  fi

  log "Backend: restart queue worker"
  php artisan queue:restart || true
  pm2 restart tiremax-queue || true

  # reload PHP-FPM so opcache picks up new code
  FPM=$(systemctl list-units --type=service --no-legend 'php*-fpm*' | awk '{print $1}' | head -1)
  [ -n "$FPM" ] && systemctl reload "$FPM" || true
}

deploy_frontend() {
  log "Frontend: install deps"
  cd "$ROOT/frontend"
  yarn install --frozen-lockfile || yarn install

  log "Frontend: build"
  yarn build

  log "Frontend: restart"
  pm2 restart tiremax-frontend
}

case "$TARGET" in
  backend)  deploy_backend ;;
  frontend) deploy_frontend ;;
  all)      deploy_backend; deploy_frontend ;;
  *) echo "Usage: $0 [backend|frontend|all]"; exit 1 ;;
esac

pm2 save >/dev/null 2>&1 || true
log "Deploy finished ($TARGET)"
