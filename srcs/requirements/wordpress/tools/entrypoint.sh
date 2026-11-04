#!/bin/bash
set -e

if [ ! -f /var/www/html/wp-includes/version.php ]; then
    echo "Installing WordPress files..."

    mkdir -p /var/www/html
    cp -a /usr/src/wordpress/. /var/www/html/
    chown -R www-data:www-data /var/www/html
fi

DB_PASS="$(cat /run/secrets/db_password)"

if [ ! -f /var/www/html/wp-config.php ]; then
    cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

    sed -i "s/database_name_here/$DB_NAME/" /var/www/html/wp-config.php
    sed -i "s/username_here/$DB_USER/" /var/www/html/wp-config.php
    sed -i "s/password_here/$DB_PASS/" /var/www/html/wp-config.php
    sed -i "s/localhost/mariadb/" /var/www/html/wp-config.php
fi

exec php-fpm8.2 -F
