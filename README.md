# Despliegue de ThingsBoard Community Edition (CE) con Docker en Ubuntu

Este documento describe el procedimiento para instalar Docker en Ubuntu y desplegar **ThingsBoard Community Edition (CE)** mediante Docker Compose.

El proceso se divide en dos etapas:

1. Instalación o validación de Docker mediante el script `install-docker.sh`.
2. Despliegue de ThingsBoard CE utilizando Docker Compose.

---

# Contenido del directorio

La estructura esperada del proyecto es la siguiente:

```text
thingsboard-ce-deploy/
├── docker-compose.yml
├── install-docker.sh
└── README.md
```

> **Importante:** el archivo `docker-compose.yml` debe encontrarse en la misma carpeta donde se ejecutarán los comandos de Docker Compose.

---

# Requisitos previos

Antes de iniciar el despliegue, verifique que dispone de:

* Ubuntu (22.04 LTS o superior recomendado).
* Acceso a una terminal.
* Usuario con permisos de `sudo`.
* Conexión a Internet.
* Archivo `docker-compose.yml`.
* Docker Compose V2 (instalado automáticamente mediante el script).

---

# Archivo incluido

## `install-docker.sh`

Este script realiza automáticamente las siguientes tareas:

* Verifica si Docker ya está instalado.
* Instala Docker únicamente si es necesario.
* Instala Docker Compose V2.
* Habilita el servicio Docker para iniciarse automáticamente con el sistema.
* Inicia el servicio Docker.
* Verifica que Docker y Docker Compose funcionen correctamente.

---

# Paso 1. Ingresar al directorio del proyecto

Desde una terminal:

```bash
cd /ruta/del/proyecto/thingsboard-ce-deploy
```

Ejemplo:

```bash
cd ~/thingsboard-ce-deploy
```

Verifique el contenido:

```bash
ls
```

Debe visualizar algo similar a:

```text
docker-compose.yml
install-docker.sh
README.md
```

---

# Paso 2. Dar permisos de ejecución

```bash
chmod +x install-docker.sh
```

---

# Paso 3. Instalar o validar Docker

Ejecute:

```bash
./install-docker.sh
```

Al finalizar, puede verificar la instalación con:

```bash
docker --version
docker compose version
```

---

# Paso 4. Validar el archivo Docker Compose

Antes de iniciar los servicios, valide que el archivo no tenga errores de sintaxis:

```bash
docker compose config
```

También puede listar los servicios disponibles:

```bash
docker compose config --services
```

La salida debe ser similar a:

```text
postgres
kafka
thingsboard-ce
```

---

# Paso 5. Iniciar ThingsBoard CE

Desde la misma carpeta donde se encuentra el archivo `docker-compose.yml`, ejecute el siguiente comando para inicializar el esquema de la base de datos y los activos del sistema.:

```bash
docker compose run --rm -e INSTALL_TB=true thingsboard-ce
```
Luego, ejecuta el siguiente comando para inicializar todos los contenedores:

```bash
docker compose up -d
```

Durante la primera ejecución Docker descargará automáticamente las imágenes necesarias y creará los volúmenes persistentes.

Además, ThingsBoard inicializará automáticamente la base de datos.

> **Nota:** la primera inicialización puede tardar entre 2 y 5 minutos dependiendo de las características del servidor.

---

# Paso 6. Verificar el estado de los servicios

Para verificar que todos los contenedores estén ejecutándose:

```bash
docker compose ps
```

Debería observar tres servicios activos:

* PostgreSQL
* Kafka
* ThingsBoard CE

---

# Paso 7. Revisar los registros (Logs)

Si desea verificar el proceso de arranque:

```bash
docker compose logs -f
```

Para visualizar únicamente los registros de ThingsBoard:

```bash
docker compose logs -f thingsboard-ce
```

Espere hasta observar mensajes indicando que el servidor ha iniciado correctamente.

---

# Paso 8. Acceder a ThingsBoard

Una vez el servicio haya iniciado, abra un navegador web.

## Si trabaja localmente

```
http://localhost:8080
```

## Si trabaja sobre un servidor remoto

```
http://IP_DEL_SERVIDOR:8080
```

Ejemplo:

```
http://192.168.1.50:8080
```

Si posteriormente configura HTTPS mediante un proxy inverso (Nginx, Apache, etc.), el acceso será:

```
https://su-dominio.com
```

---

# Credenciales iniciales

En una instalación limpia de ThingsBoard Community Edition, utilice las siguientes credenciales:

| Rol                  | Usuario                    | Contraseña |
| -------------------- | -------------------------- | ---------- |
| System Administrator | `sysadmin@thingsboard.org` | `sysadmin` |

Después del primer inicio de sesión se recomienda cambiar la contraseña del administrador.

---

# Comandos útiles

## Ver estado de los servicios

```bash
docker compose ps
```

---

## Ver todos los logs

```bash
docker compose logs -f
```

---

## Ver únicamente los logs de ThingsBoard

```bash
docker compose logs -f thingsboard-ce
```

---

## Detener los servicios

```bash
docker compose down
```

---

## Iniciar nuevamente

```bash
docker compose up -d
```

---

## Reiniciar únicamente ThingsBoard

```bash
docker compose restart thingsboard-ce
```

---

## Actualizar las imágenes

```bash
docker compose pull
docker compose up -d
```

---

## Validar la configuración

```bash
docker compose config
```

---

## Listar los servicios

```bash
docker compose config --services
```

---

# Ejecución completa

Una instalación desde cero puede realizarse ejecutando los siguientes comandos:

```bash
chmod +x install-docker.sh

./install-docker.sh

docker compose config

docker compose run --rm -e INSTALL_TB=true thingsboard-ce

docker compose up -d

docker compose ps
```

Una vez iniciado el servicio, acceda desde el navegador:

```
http://localhost:8080
```

o

```
http://IP_DEL_SERVIDOR:8080
```

Inicie sesión utilizando:

```
Usuario:    sysadmin@thingsboard.org
Contraseña: sysadmin
```

---


# Consideraciones importantes

* No es necesario acceder a ninguna carpeta adicional para ejecutar los comandos.
* El archivo `docker-compose.yml` debe estar en el mismo directorio donde se ejecutan los comandos.
* Docker Compose V2 utiliza el comando `docker compose` y no `docker-compose`.
* Durante el primer inicio, ThingsBoard inicializa automáticamente la base de datos; este proceso puede tardar varios minutos.
* Los datos de PostgreSQL y Kafka permanecen almacenados en los volúmenes Docker definidos en el archivo `docker-compose.yml`, incluso si los contenedores son detenidos o reiniciados.
* Si el servidor estará expuesto a Internet, se recomienda configurar HTTPS mediante un proxy inverso como Nginx y utilizar un certificado SSL emitido por Let's Encrypt.
