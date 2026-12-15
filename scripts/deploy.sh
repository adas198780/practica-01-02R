#!/bin/bash

# Mostramos los comandos y paramos si hay un error
set -ex

# Cargamos las variables de configuración (DB_NAME, DB_USER, DB_PASSWORD)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/.env"

# Instalamos git
apt install git -y

# Descargamos la aplicación (borramos antes cualquier copia anterior)
rm -rf /tmp/iaw-practica-lamp
git clone https://github.com/josejuansanchez/iaw-practica-lamp.git /tmp/iaw-practica-lamp

# Eliminamos la página por defecto de Apache y copiamos el código de la aplicación
rm -f /var/www/html/index.html
cp -r /tmp/iaw-practica-lamp/src/* /var/www/html

# Escribimos los datos de conexión a la base de datos en config.php
sed -i "s/database_name_here/$DB_NAME/" /var/www/html/config.php
sed -i "s/username_here/$DB_USER/" /var/www/html/config.php
sed -i "s/password_here/$DB_PASSWORD/" /var/www/html/config.php

# Creamos la base de datos y el usuario (se puede ejecutar varias veces)
mysql -u root <<< "DROP DATABASE IF EXISTS $DB_NAME"
mysql -u root <<< "CREATE DATABASE $DB_NAME CHARSET utf8mb4"
mysql -u root <<< "DROP USER IF EXISTS '$DB_USER'@'localhost'"
mysql -u root <<< "CREATE USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD'"
mysql -u root <<< "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost'"

# Creamos la tabla users a partir del script SQL de la aplicación
mysql -u root $DB_NAME < /tmp/iaw-practica-lamp/db/database.sql

# El propietario de /var/www/html pasa a ser el usuario de Apache
chown -R www-data:www-data /var/www/html

# Reiniciamos Apache
systemctl restart apache2
