#!/bin/sh
set -e
PORT="${PORT:-3000}"
sed -i "s/^Listen .*/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:[0-9]*>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf
cd /var/www/html
sed -i "s/lock_password=.*/lock_password=${LOCK_PASSWORD:-1234}/" config.ini
sed -i 's/allow_lan = false/allow_lan = true/; s/prefer_drm = true/prefer_drm = false/; s/^proxy = true/proxy = false/' config.ini
sed -i "s/hostname = \"\"/hostname = \"${SITE_HOSTNAME:-h21live.onvoroa.com}\"/" config.ini
if [ -n "$SITE_PASSWORD" ]; then
  HASH=$(openssl passwd -apr1 "$SITE_PASSWORD")
  printf 'hari:%s\n' "$HASH" > /var/www/.htpasswd
  printf 'AuthType Basic\nAuthName "H21 Live"\nAuthUserFile /var/www/.htpasswd\nRequire valid-user\n' > /tmp/auth.htaccess
  cat .htaccess >> /tmp/auth.htaccess
  mv /tmp/auth.htaccess .htaccess
fi
mkdir -p storage
chown -R www-data:www-data storage config.ini
exec apache2-foreground
