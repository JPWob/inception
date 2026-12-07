#!/bin/sh
set -e

# Read passwords from Docker secrets if you use them, otherwise rely on .env
DB_PASS=$(cat /run/secrets/db_password)
WP_ADMIN_PASS=$(cat /run/secrets/wp_admin_password)
WP_USER_PASS=$(cat /run/secrets/wp_user_password)

# 1. Wait for MariaDB to accept connections
until mariadb-admin ping -h"mariadb" -u"$MYSQL_USER" -p"$DB_PASS" --silent; do
    sleep 2
done

cd /var/www/html

# 2. Only download and configure WordPress if wp-config.php doesn't exist yet
if [ ! -f wp-config.php ]; then
    wp core download --force --allow-root

    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASS" \
        --dbhost="mariadb:3306" \
        --allow-root

    # Admin username MUST NOT contain 'admin' or 'administrator' (case-insensitive)
    wp core install \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASS" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root

    # Create the second required WordPress user
    wp user create \
        "$WP_USER" "$WP_USER_EMAIL" \
        --role=author \
        --user_pass="$WP_USER_PASS" \
        --allow-root
fi

# 3. Fix ownership for NGINX/PHP-FPM
chown -R www-data:www-data /var/www/html

# 4. Run php-fpm in the foreground as PID 1 (adjust version number to match your base image)
exec php-fpm8.2 -F