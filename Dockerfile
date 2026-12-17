FROM lscr.io/linuxserver/grav:latest

RUN rm -rf /config/www/user
COPY ./user /config/www/user
COPY ./user/config /site-config
RUN rm -f /site-config/security-private.php /site-config/plugins/api-private.php
COPY --chmod=755 scripts/refresh_grav_config.sh /custom-cont-init.d/10-refresh-grav-config
