#!/bin/bash

# check if already init or not, then run the server and create a database and a user and give him perm to database
# then shutdown the temp proccess and run it with a main proccess


set -e


if [ ! -f /var/lib/mysql/initialized ]; then
    mariadbd --user=mysql &

    i=0
    while ! mariadb-admin ping && ((i < 30)); do
        sleep 1
        i=$((i + 1))
    done

    mariadb --execute "CREATE DATABASE ${DATABASE_NAME};"
    mariadb --execute "CREATE USER ${DATABASE_USER_NAME} IDENTIFIED BY '${DATABASE_USER_PASSWORD}';"
    mariadb --execute "GRANT ALL PRIVILEGES ON ${DATABASE_NAME}.* TO ${DATABASE_USER_NAME}@'%';"
    mariadb --execute "ALTER USER root@localhost IDENTIFIED BY '${DB_ROOT_PASS}'"

    mariadb-admin -p${DB_ROOT_PASS} shutdown
    touch /var/lib/mysql/initialized
fi

exec mariadbd --user=mysql --bind-address=0.0.0.0
