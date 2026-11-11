#!/bin/bash
set -e

if [ ! -f /var/www/html/wp-includes/version.php ]; then
    echo "Installing WordPress files..."

    mkdir -p /var/www/html
    cp -a /usr/src/wordpress/. /var/www/html/
    chown -R www-data:www-data /var/www/html
fi

DB_PASS="$(cat /run/secrets/db_password)"
WP_ADMIN_PASS="$(sed -n 's/^Password: //p' /run/secrets/wp_password | head -n 1)"
WP_SUBSCRIBER_PASS="$(sed -n 's/^Password: //p' /run/secrets/wp_password | tail -n 1)"

if [ -z "$WP_ADMIN_PASS" ] || [ -z "$WP_SUBSCRIBER_PASS" ]; then
    echo "Error: WordPress passwords could not be read."
    exit 1
fi

if [ ! -f /var/www/html/wp-config.php ]; then
    echo "Creating wp-config.php..."

    wp config create \
        --path=/var/www/html \
        --dbname="$DB_NAME" \
        --dbuser="$DB_USER" \
        --dbpass="$DB_PASS" \
        --dbhost=mariadb \
        --allow-root
fi

echo "Waiting for MariaDB..."

attempt=0

until DB_PASS="$DB_PASS" php -r '
    mysqli_report(MYSQLI_REPORT_OFF);
    $db = new mysqli("mariadb", getenv("DB_USER"), getenv("DB_PASS"), getenv("DB_NAME"));
    exit($db->connect_errno ? 1 : 0);
'; do
    attempt=$((attempt + 1))

    if [ "$attempt" -ge 30 ]; then
        echo "Error: MariaDB is not available."
        exit 1
    fi

    sleep 2
done

if ! wp core is-installed --path=/var/www/html --allow-root; then
    echo "Installing WordPress..."

    wp core install \
        --path=/var/www/html \
        --url="https://imelero-.42.fr" \
        --title="Inception" \
        --admin_user="nacho42" \
        --admin_password="$WP_ADMIN_PASS" \
        --admin_email="nacho@example.com" \
        --skip-email \
        --allow-root
fi

if ! wp user get suscriptor --path=/var/www/html --allow-root >/dev/null 2>&1; then
    echo "Creating subscriber..."

    wp user create suscriptor suscriptor@example.com \
        --path=/var/www/html \
        --role=subscriber \
        --user_pass="$WP_SUBSCRIBER_PASS" \
        --allow-root
fi

chown -R www-data:www-data /var/www/html

echo "WordPress is ready!"

exec php-fpm8.2 -F
