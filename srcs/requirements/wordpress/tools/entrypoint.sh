#!/bin/sh
set -e

# Read passwords from Docker secrets if you use them, otherwise rely on .env
DB_PASS=$(cat /run/secrets/db_password)
WP_ADMIN_PASS=$(cat /run/secrets/wp_admin_password)
WP_USER_PASS=$(cat /run/secrets/wp_user_password)


until mariadb-admin ping -h"mariadb" -u"$MYSQL_USER" -p"$DB_PASS" --silent; do
    sleep 2
done

cd /var/www/html

if [ ! -f wp-config.php ]; then
    wp core download --force --allow-root   #Uses WP-CLI to download the official WordPress PHP source files into /var/www/html
                                            #--allow-root is needed because Docker entrypoints run as root by default.
    
    #Every time someone visits your website, WordPress reads this file first to learn how to connect to your MariaDB database
    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASS" \
        --dbhost="mariadb:3306" \
        --allow-root

    #connect to mariab, create, configure and fill database with the WordPress tables
    wp core install \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASS" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root

    # Create the second required WordPress Guest user
    wp user create \
        "$WP_USER" "$WP_USER_EMAIL" \
        --role=author \
        --user_pass="$WP_USER_PASS" \
        --allow-root
fi

# 3. Changes ownership of every WordPress file from root to www-data
chown -R www-data:www-data /var/www/html

# 4.-F forces PHP-FPM to run in the foreground instead of daemonizing into the background
exec php-fpm8.2 -F