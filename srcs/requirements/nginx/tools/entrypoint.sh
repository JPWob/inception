#!/bin/sh
set -e

# 1. Generate a self-signed SSL certificate if it doesn't exist yet
if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=DE/L=Berlin/O=42/OU=42/CN=${DOMAIN_NAME}"
fi

# 2. Inject your DOMAIN_NAME from .env into the NGINX config
sed -i "s/DOMAIN_NAME_PLACEHOLDER/${DOMAIN_NAME}/g" /etc/nginx/conf.d/default.conf

# 3. Start NGINX in the foreground as PID 1
exec nginx -g "daemon off;"