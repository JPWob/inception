FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php-fpm \
    php-mysql \
    php-zip \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Install WP-CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Copy PHP-FPM pool config (adjust path if using a different PHP version or Alpine)
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
RUN mkdir -p /run/php

# Copy and prepare entrypoint
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /var/www/html 
EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]