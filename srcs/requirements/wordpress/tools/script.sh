#!/bin/bash

set -e


i=0
while ! mariadb-admin ping --host=mariadb -u${DATABASE_USER_NAME} -p${DB_ROOT_PASS} && ((i < 40)); do
    sleep 1
    i=$((i + 1))
done


if [ ! -f /wordpress/wp-config.php ]; then
    php /my_cli config create --allow-root --path="/wordpress" --dbname=${DATABASE_NAME} --dbuser=${DATABASE_USER_NAME}\
        --dbhost="mariadb" --dbpass=${DATABASE_USER_PASSWORD}
fi



if [ ! -f /wordpress/already_core_installed ];then
    php /my_cli core install --allow-root --path="/wordpress" --url=${URL} --title=${TITLE} \
        --admin_user=${WORDPRESS_ADMIN_NAME} --admin_email=${WORDPRESS_ADMIN_EMAIL} --admin_password=${WORDPRESS_ADMIN_PASSWORD}

    touch /wordpress/already_core_installed
fi



if [ ! -f /wordpress/already_second_user ]; then
    php /my_cli user create --allow-root --path="/wordpress"   ${WORDPRESS_USER}\
        hamzaelachhab99@gmail.com --user_pass=${WORDPRESS_USER_PASS} --role=author

    touch /wordpress/already_second_user
fi



php /my_cli --allow-root --path=/wordpress option update siteurl ${URL}
php /my_cli --allow-root --path=/wordpress option update home ${URL}
sed -i "s|^listen =.*|listen = 0.0.0.0:9000|" /etc/php/8.2/fpm/pool.d/www.conf
chown www-data -R /wordpress


exec php-fpm8.2 --nodaemonize
