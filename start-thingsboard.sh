#!/bin/bash

set -e

echo "=========================================="
echo " Despliegue de ThingsBoard PE con Docker"
echo "=========================================="

# Obtener la ruta donde está ubicado el script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$SCRIPT_DIR"

echo "Directorio de trabajo:"
pwd

echo "Validando instalación de Docker..."

if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker no está instalado."
    echo "Ejecuta primero: ./install-docker.sh"
    exit 1
fi

echo "Docker encontrado:"
docker --version

echo "Validando Docker Compose..."

if ! docker compose version >/dev/null 2>&1; then
    echo "ERROR: Docker Compose Plugin no está instalado o no está disponible."
    exit 1
fi

docker compose version

echo "Validando que exista el archivo docker-compose.yml..."

if [ ! -f "docker-compose.yml" ]; then
    echo "ERROR: No se encontró el archivo docker-compose.yml en:"
    pwd
    echo "Asegúrate de que este script esté en la misma carpeta que docker-compose.yml"
    exit 1
fi

echo "Validando que el servicio thingsboard-pe exista en docker-compose.yml..."

if ! docker compose config --services | grep -qx "thingsboard-pe"; then
    echo "ERROR: No se encontró el servicio 'thingsboard-pe' en docker-compose.yml"
    echo "Servicios detectados:"
    docker compose config --services
    exit 1
fi

echo "Iniciando servicio Docker si no está activo..."

if ! systemctl is-active --quiet docker; then
    sudo systemctl start docker
fi

echo "Ejecutando instalación inicial de ThingsBoard PE..."
docker compose run --rm -e INSTALL_TB=true thingsboard-pe

echo "Levantando servicios en segundo plano..."
docker compose up -d

echo "Mostrando estado de los contenedores..."
docker compose ps

echo "=========================================="
echo " ThingsBoard PE fue desplegado correctamente"
echo "=========================================="