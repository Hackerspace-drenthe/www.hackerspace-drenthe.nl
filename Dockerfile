FROM lscr.io/linuxserver/grav:latest

RUN rm -rf /config/www/user
COPY ./user /config/www/user

