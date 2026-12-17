#!/bin/sh
set -eu

config=/config/www/user/config
mkdir -p "$config/plugins"
find "$config" -mindepth 1 -maxdepth 1 ! -name security-private.php ! -name plugins -exec rm -rf -- {} +
find "$config/plugins" -mindepth 1 -maxdepth 1 ! -name api-private.php -exec rm -rf -- {} +
cp -a /site-config/. "$config/"
chown -R "${PUID:-1000}:${PGID:-1000}" "$config"
