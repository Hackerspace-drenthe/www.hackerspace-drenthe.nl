#!/usr/bin/env bash
set -euo pipefail

# Example usage:
#   LIVE_HOST=user@server LIVE_PATH=/opt/www.hackerspace-drenthe.nl ./scripts/deploy_with_delete_example.sh
#
# This deploy style prevents stale files after renames (e.g. 001.foo -> 044.foo)
# by syncing with --delete before rebuilding/restarting containers.

: "${LIVE_HOST:?Set LIVE_HOST, e.g. user@server}"
: "${LIVE_PATH:?Set LIVE_PATH on live host}"

rsync -az --delete \
  --exclude '.git/' \
  --exclude '.venv/' \
  ./ "${LIVE_HOST}:${LIVE_PATH}/"

ssh "${LIVE_HOST}" bash -s -- "${LIVE_PATH}" <<'EOF'
  set -euo pipefail
  cd "$1"
  docker compose build --pull grav

  old_container=$(docker compose ps -aq grav)
  if [ -n "$old_container" ]; then
    docker compose stop grav
    tmp=$(mktemp -d)
    helper=
    cleanup() {
      if [ -n "$helper" ]; then docker rm -f "$helper" >/dev/null || true; fi
      rm -rf "$tmp"
    }
    trap cleanup EXIT
    docker cp "$old_container:/config/www/user/config/." "$tmp/"
    helper=$(docker compose run -d --no-deps --entrypoint sleep grav 600)
    for file in security-private.php plugins/api-private.php; do
      if [ -f "$tmp/$file" ]; then
        docker cp "$tmp/$file" "$helper:/config/www/user/config/$file"
      fi
    done
    cleanup
    trap - EXIT
  fi

  docker compose up -d --force-recreate --renew-anon-volumes grav
  docker compose exec -w /app/www/public -T grav php bin/grav clearcache --no-interaction || true
EOF

python3 scripts/check_live_news_duplicates.py "https://hackerspace-drenthe.nl"
