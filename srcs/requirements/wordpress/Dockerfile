FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
        php-fpm \
        php-cli \
        php-mysql \
        curl \
        tar && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    -o /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp

RUN mkdir -p /usr/src/wordpress && \
    curl -o /tmp/wordpress.tar.gz https://wordpress.org/latest.tar.gz && \
    tar -xzf /tmp/wordpress.tar.gz --strip-components=1 -C /usr/src/wordpress && \
    rm /tmp/wordpress.tar.gz

RUN chown -R www-data:www-data /usr/src/wordpress

RUN sed -i 's|^listen = .*|listen = 9000|' /etc/php/8.2/fpm/pool.d/www.conf

COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
