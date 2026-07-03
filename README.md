# Despliegue de ThingsBoard PE con Docker en Ubuntu

Este repositorio contiene los scripts necesarios para instalar Docker en Ubuntu y desplegar ThingsBoard PE mediante Docker Compose.

## Contenido del directorio

La estructura esperada de archivos es la siguiente:

```bash
thingsboard/
├── docker-compose.yml
├── install-docker.sh
├── start-thingsboard.sh
└── README.md
```

> Importante: el archivo `docker-compose.yml` debe estar en la misma carpeta que los scripts.

## Requisitos previos

Antes de ejecutar los scripts, asegúrese de contar con:

* Una máquina con Ubuntu.
* Acceso a una terminal.
* Usuario con permisos de `sudo`.
* Conexión a internet.
* Archivo `docker-compose.yml` correctamente configurado.
* Servicio `thingsboard-pe` definido dentro del archivo `docker-compose.yml`.

Docker recomienda instalar Docker Engine en Ubuntu desde su repositorio oficial de paquetes `apt`, incluyendo el plugin moderno de Docker Compose, el cual se ejecuta con el comando `docker compose`.

## Archivos incluidos

### `install-docker.sh`

Este script valida si Docker ya está instalado en el sistema.

Si Docker ya existe, omite la instalación y solo valida que el servicio esté activo.

Si Docker no está instalado, realiza la instalación de:

```bash
docker-ce
docker-ce-cli
containerd.io
docker-buildx-plugin
docker-compose-plugin
```

Además, habilita Docker para que se inicie automáticamente con el sistema.

### `start-thingsboard.sh`

Este script realiza el despliegue de ThingsBoard PE usando Docker Compose.

Ejecuta los siguientes comandos:

```bash
docker compose run --rm -e INSTALL_TB=true thingsboard-pe
docker compose up -d
```

El script trabaja directamente desde la carpeta donde se encuentra ubicado, por lo que no es necesario ingresar manualmente a una carpeta adicional.

## Paso 1: Ubicarse en la carpeta del proyecto

Desde la terminal, ingrese a la carpeta donde se encuentran los archivos:

```bash
cd /ruta/del/proyecto/thingsboard
```

Ejemplo:

```bash
cd ~/thingsboard
```

Verifique que los archivos estén presentes:

```bash
ls
```

Debe observar algo similar a:

```bash
docker-compose.yml
install-docker.sh
start-thingsboard.sh
README.md
```

## Paso 2: Dar permisos de ejecución a los scripts

Ejecute:

```bash
chmod +x install-docker.sh
chmod +x start-thingsboard.sh
```

Esto permite que los scripts puedan ejecutarse directamente desde la terminal.

## Paso 3: Instalar o validar Docker

Ejecute:

```bash
./install-docker.sh
```

El script hará una de estas dos acciones:

1. Si Docker ya está instalado, validará su versión y el estado del servicio.
2. Si Docker no está instalado, realizará la instalación completa.

Al finalizar, debería ver una validación similar a:

```bash
Docker fue instalado correctamente
```

También puede validar manualmente con:

```bash
docker --version
docker compose version
```

## Paso 4: Levantar ThingsBoard PE

Una vez Docker esté instalado, ejecute:

```bash
./start-thingsboard.sh
```

Este script realizará la instalación inicial de ThingsBoard PE con:

```bash
docker compose run --rm -e INSTALL_TB=true thingsboard-pe
```

Luego levantará los servicios en segundo plano con:

```bash
docker compose up -d
```

Al finalizar, mostrará el estado de los contenedores con:

```bash
docker compose ps
```

## Paso 5: Verificar el estado de los contenedores

Para consultar el estado de los servicios en cualquier momento, ejecute:

```bash
docker compose ps
```

Para ver los logs generales:

```bash
docker compose logs -f
```

Para ver los logs específicos del servicio de ThingsBoard PE:

```bash
docker compose logs -f thingsboard-pe
```

## Paso 6: Ingresar a ThingsBoard desde el navegador

Una vez los servicios estén levantados correctamente, abra ThingsBoard desde un navegador web.

Si está trabajando directamente en la máquina donde se desplegó ThingsBoard, puede ingresar a:

```bash
http://localhost:8080
```

Si está trabajando en un servidor remoto, debe ingresar usando la dirección IP pública o el dominio configurado:

```bash
http://IP_DEL_SERVIDOR:8080
```

Ejemplo:

```bash
http://192.168.1.100:8080
```

O, si tiene un dominio configurado:

```bash
http://iot.midominio.com:8080
```

Una vez cargue la página de inicio de sesión de ThingsBoard, utilice las siguientes credenciales de administrador del sistema:

| Rol                  | Email                      | Contraseña | 
| -------------------- | -------------------------- | ---------- | 
| System Administrator | `sysadmin@thingsboard.org` | `sysadmin` |

Después de ingresar, se recomienda cambiar la contraseña por seguridad, especialmente si el servidor estará expuesto a internet.

Para cambiar la contraseña:

1. Ingrese con el usuario `sysadmin@thingsboard.org`.
2. Vaya al perfil de usuario.
3. Seleccione la opción de cambio de contraseña.
4. Defina una nueva contraseña segura.

> Nota: si ThingsBoard fue configurado detrás de un proxy inverso con HTTPS, el acceso se realizará usando el dominio configurado, por ejemplo:

```bash
https://iot.midominio.com
```


## Comandos útiles

### Detener los servicios

```bash
docker compose down
```

### Levantar nuevamente los servicios

```bash
docker compose up -d
```

### Reiniciar los servicios

```bash
docker compose restart
```

### Ver servicios definidos en el archivo Compose

```bash
docker compose config --services
```

### Validar el archivo `docker-compose.yml`

```bash
docker compose config
```

## Consideraciones importantes

La primera ejecución de:

```bash
docker compose run --rm -e INSTALL_TB=true thingsboard-pe
```

debe realizarse para inicializar ThingsBoard PE.

Después de esa primera instalación, normalmente solo será necesario levantar los servicios con:

```bash
docker compose up -d
```

No obstante, si se elimina la base de datos, los volúmenes o se realiza una reinstalación completa, puede ser necesario ejecutar nuevamente el comando de instalación inicial.

## Ejecución sin `sudo`

Dependiendo de la configuración del sistema, es posible que el usuario no tenga permisos para ejecutar Docker sin `sudo`.

Si aparece un error de permisos como:

```bash
permission denied while trying to connect to the Docker daemon socket
```

puede agregar el usuario actual al grupo `docker`:

```bash
sudo usermod -aG docker $USER
```

Luego cierre sesión y vuelva a ingresar, o ejecute:

```bash
newgrp docker
```

Docker documenta este paso como una configuración posterior opcional para permitir el uso de Docker como usuario no root.

## Errores comunes

### Error: Docker no está instalado

Mensaje posible:

```bash
ERROR: Docker no está instalado.
Ejecuta primero: ./install-docker.sh
```

Solución:

```bash
./install-docker.sh
```

### Error: No se encontró `docker-compose.yml`

Mensaje posible:

```bash
ERROR: No se encontró el archivo docker-compose.yml
```

Solución:

Verifique que el archivo `docker-compose.yml` esté en la misma carpeta que el script `start-thingsboard.sh`.

Puede validarlo con:

```bash
ls
```

### Error: No se encontró el servicio `thingsboard-pe`

Mensaje posible:

```bash
ERROR: No se encontró el servicio 'thingsboard-pe' en docker-compose.yml
```

Solución:

Abra el archivo `docker-compose.yml` y verifique que exista un servicio llamado exactamente:

```yaml
services:
  thingsboard-pe:
```

El nombre debe coincidir con el usado por el script.

### Error: Docker Compose no está disponible

Mensaje posible:

```bash
docker: 'compose' is not a docker command
```

Solución:

Instale el plugin de Docker Compose:

```bash
sudo apt update
sudo apt install -y docker-compose-plugin
```

Luego valide:

```bash
docker compose version
```

### Error: El servicio Docker no está activo

Solución:

```bash
sudo systemctl start docker
sudo systemctl enable docker
```

Luego valide:

```bash
systemctl status docker
```

Docker permite configurar el servicio para iniciar automáticamente con systemd durante el arranque del sistema.

## Recomendación de ejecución completa

Para una instalación desde cero, ejecute los comandos en este orden:

```bash
chmod +x install-docker.sh
chmod +x start-thingsboard.sh

./install-docker.sh
./start-thingsboard.sh
```

## Notas finales

* No es necesario acceder a una carpeta llamada `thingsboard-deploy-template`.
* Los scripts deben estar al mismo nivel que el archivo `docker-compose.yml`.
* El despliegue utiliza Docker Compose V2, por lo que el comando correcto es `docker compose`, no `docker-compose`.
* Si se trabaja en un servidor remoto, asegúrese de que los puertos requeridos por ThingsBoard estén habilitados en el firewall del sistema y en las reglas de red del proveedor cloud.
