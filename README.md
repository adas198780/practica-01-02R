# Práctica 1.2: Despliegue de una aplicación web LAMP sencilla

Despliegue de la aplicación [iaw-practica-lamp](https://github.com/josejuansanchez/iaw-practica-lamp) en una instancia EC2 de AWS con Ubuntu Server. La instalación de la pila LAMP y el despliegue de la aplicación se hacen con dos scripts de Bash.

Repositorio: https://github.com/adas198780/practica-01-02R

## Estructura del repositorio

```
.
├── README.md
├── conf/000-default.conf     # VirtualHost de Apache
├── images/                   # capturas
└── scripts/
    ├── .env.example          # variables sin valores
    ├── install_lamp.sh       # instala Apache, PHP y MySQL
    └── deploy.sh             # despliega la aplicación
```

El archivo `.env` con las contraseñas no se sube a GitHub (está en `.gitignore`). En el repositorio solo está `.env.example`.

## 1. Instancia en AWS

Se usa una instancia EC2 con Ubuntu Server 26.04 LTS (`t3.small`) y la clave `vockey`. Tiene asociada la IP elástica **3.83.18.213**.

![Instancia con IP elástica](images/01-instancia.png)

## 2. Grupo de seguridad

Además de SSH (22), HTTP (80) y HTTPS (443), se añade una regla **All ICMP - IPv4** para poder hacer ping a la instancia.

![Añadiendo la regla ICMP](images/02-regla-icmp.png)

![Reglas de entrada del grupo de seguridad](images/03-grupo-seguridad.png)

## 3. Descargar el repositorio y crear el `.env`

Desde la consola del servidor (EC2 Instance Connect):

```bash
git clone https://github.com/adas198780/practica-01-02R.git
cd ~/practica-01-02R/scripts
printf 'DB_NAME=lamp_db\nDB_USER=lamp_user\nDB_PASSWORD=lamp_pass_2026\n' > .env
cat .env
```

El `.env` guarda el nombre de la base de datos, el usuario y la contraseña que usa `deploy.sh`.

![Archivo .env](images/04-env.png)

## 4. Instalar la pila LAMP

```bash
sudo bash install_lamp.sh
```

El script actualiza el sistema, instala Apache, copia el VirtualHost de `conf/000-default.conf`, instala PHP, activa el módulo `rewrite` e instala MySQL.

![Final de install_lamp.sh](images/05-install-lamp.png)

## 5. Desplegar la aplicación

```bash
sudo bash deploy.sh
```

El script clona la aplicación, copia la carpeta `src` a `/var/www/html`, escribe en `config.php` los datos del `.env`, crea la base de datos y el usuario de MySQL, crea la tabla con `database.sql` y reinicia Apache.

![Final de deploy.sh](images/06-deploy.png)

## 6. Comprobación

Al abrir `http://3.83.18.213` en el navegador aparece la aplicación.

![Aplicación funcionando](images/07-aplicacion.png)

Se añade un dato con **Add New Data**:

![Dato añadido](images/08-dato-anadido.png)

Y aparece en la tabla:

![Registro en la tabla](images/09-registro.png)

## 7. Ping

Gracias a la regla ICMP, la instancia responde al ping:

![Ping a la instancia](images/10-ping.png)
