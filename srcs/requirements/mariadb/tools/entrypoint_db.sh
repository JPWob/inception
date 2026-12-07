#!/bin/bash
set -e

# Read passwords from Docker secrets (or fallback to env vars)
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# MariaDB needs a directory for its Unix socket file (/run/mysqld/mysqld.sock). Bare images often don't have this directory
# Ensure runtime directory exists with proper ownership
mkdir -p /run/mysqld
#give ownership to the mysql user:
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Initialize wordpress database (empty) if it doesn't exist
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

    # run mysqld in bootstrap mode to create the database and user, then exit
    mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}'; 
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF
fi

# Replace current shell process with MariaDB daemon as PID 1
exec mysqld --user=mysql --console

#(Note: Using mysqld --bootstrap avoids starting and stopping a background daemon with service or sleep loops during initialization, cleanly satisfying the subject's PID 1 and anti-hack rules.)
#docker compose -f srcs/docker-compose.yml up -d --build mariadb