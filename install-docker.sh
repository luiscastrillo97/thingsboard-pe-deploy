#!/bin/bash

set -e

echo "=========================================="
echo " Validando instalación de Docker"
echo "=========================================="

# Validar si Docker ya está instalado
if command -v docker >/dev/null 2>&1; then
    echo "Docker ya se encuentra instalado."
    docker --version

    echo "Validando servicio de Docker..."

    if systemctl is-active --quiet docker; then
        echo "El servicio Docker ya está activo."
    else
        echo "Docker está instalado, pero el servicio no está activo. Iniciando servicio..."
        sudo systemctl start docker
    fi

    echo "Habilitando Docker para iniciar con el sistema..."
    sudo systemctl enable docker

    echo "Instalación/validación de Docker finalizada."
    exit 0
fi

echo "Docker no está instalado. Iniciando instalación..."

echo "Actualizando paquetes..."
sudo apt update

echo "Instalando dependencias necesarias..."
sudo apt install -y ca-certificates curl gnupg

echo "Creando directorio para llaves de repositorios..."
sudo install -m 0755 -d /etc/apt/keyrings

echo "Descargando llave GPG oficial de Docker..."
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc

echo "Asignando permisos a la llave GPG..."
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo "Agregando repositorio oficial de Docker..."
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

echo "Actualizando lista de paquetes..."
sudo apt update

echo "Instalando Docker Engine y Docker Compose Plugin..."
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "Habilitando e iniciando Docker..."
sudo systemctl enable docker
sudo systemctl start docker

echo "Validando instalación..."
docker --version
docker compose version

echo "Ejecutando prueba básica con hello-world..."
sudo docker run --rm hello-world

echo "=========================================="
echo " Docker fue instalado correctamente"
echo "=========================================="