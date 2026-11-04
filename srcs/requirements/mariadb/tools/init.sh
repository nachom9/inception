#!/bin/bash
set -e

DB_PASS="$(cat /run/secrets/db_password)"

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "First initialization"

    chown -R mysql:mysql /var/lib/mysql

    mariadb-install-db --user=mysql

    mariadbd --user=mysql --skip-networking &
    PID=$!

    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent; do
        sleep 1
    done

    mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS $DB_NAME;
CREATE USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'%';
DROP DATABASE IF EXISTS test;
SQL

    mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
    wait "$PID"
fi

exec mariadbd --user=mysql
