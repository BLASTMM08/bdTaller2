#!/bin/bash
# Taller 2 - Contenedor MariaDB para servicios_digitales
set -e

CONTAINER_NAME="parcial_db"

if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo "=== Contenedor ${CONTAINER_NAME} ya existe ==="
  docker start "${CONTAINER_NAME}" 2>/dev/null || true
else
  echo "=== Descargando imagen MariaDB ==="
  docker pull mariadb:11

  echo "=== Creando contenedor ${CONTAINER_NAME} ==="
  docker run --name "${CONTAINER_NAME}" \
    -e MARIADB_ROOT_PASSWORD='Root123*' \
    -e MARIADB_DATABASE=servicios_digitales \
    -e MARIADB_USER=dba_parcial \
    -e MARIADB_PASSWORD='Dba123*' \
    -p 3307:3306 \
    -d mariadb:11
fi

echo "=== Esperando que MariaDB esté listo ==="
for i in $(seq 1 30); do
  if docker exec "${CONTAINER_NAME}" mariadb -u dba_parcial -p'Dba123*' -e "SELECT 1" &>/dev/null; then
    echo "MariaDB listo."
    break
  fi
  sleep 2
done

echo "=== Cargando schema.sql ==="
docker exec -i "${CONTAINER_NAME}" mariadb -u dba_parcial -p'Dba123*' < "$(dirname "$0")/../schema.sql"

echo "=== Contenedor listo en puerto 3307 ==="
docker ps --filter name="${CONTAINER_NAME}"
