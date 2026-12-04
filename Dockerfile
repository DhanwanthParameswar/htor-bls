# Demo image for k3s (lms.dhanwanth.com). Code only, no secrets: DB credentials come from env
# (DB_HOST, DB_USER, DB_PASS). The same image runs the nightly reseed (deploy/reseed-demo-db.sh).
FROM php:8.1-apache
RUN docker-php-ext-install mysqli \
 && apt-get update \
 && apt-get install -y --no-install-recommends mariadb-client \
 && rm -rf /var/lib/apt/lists/* \
 && printf '[client]\nskip-ssl\n' > /etc/mysql/conf.d/zz-no-ssl.cnf
# The MariaDB 11 client demands TLS by default; the DB is in-pod on 127.0.0.1 without TLS.
# Same behaviour as the nginx vhost: unknown paths go to index.php, dotfiles are denied.
RUN printf '%s\n' \
      '<Directory /var/www/html>' \
      '  FallbackResource /index.php' \
      '</Directory>' \
      '<LocationMatch "/\.">' \
      '  Require all denied' \
      '</LocationMatch>' \
      'ServerTokens Prod' \
      'ServerSignature Off' \
      > /etc/apache2/conf-available/htorbls.conf \
 && a2enconf htorbls \
 && echo 'expose_php = Off' > /usr/local/etc/php/conf.d/htorbls.ini
COPY . /var/www/html/
RUN mkdir -p /var/www/html/images/books && chown -R www-data:www-data /var/www/html/images/books
