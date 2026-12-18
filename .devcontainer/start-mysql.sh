#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="cakeshop-mysql"
NETWORK_NAME="cakeshop-dev"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
HOST_WORKSPACE_DIR="${LOCAL_WORKSPACE_FOLDER:-${WORKSPACE_DIR}}"

if ! docker info >/dev/null 2>&1; then
    echo "Docker is not available; cannot start the development database." >&2
    exit 1
fi

if ! docker network inspect "${NETWORK_NAME}" >/dev/null 2>&1; then
    docker network create "${NETWORK_NAME}" >/dev/null
fi

# Docker network connect is not idempotent, so an existing connection is fine.
docker network connect "${NETWORK_NAME}" "${HOSTNAME}" 2>/dev/null || true

if ! docker container inspect "${CONTAINER_NAME}" >/dev/null 2>&1; then
    docker run --detach \
        --name "${CONTAINER_NAME}" \
        --network "${NETWORK_NAME}" \
        --restart unless-stopped \
        --env MYSQL_ROOT_PASSWORD=cakeshop_root_dev \
        --env MYSQL_DATABASE=cookieshop \
        --env MYSQL_USER=cakeshop \
        --env MYSQL_PASSWORD=cakeshop_dev \
        --volume cakeshop-mysql-data:/var/lib/mysql \
        --volume "${HOST_WORKSPACE_DIR}/CakeShopNew.sql:/docker-entrypoint-initdb.d/10-cakeshop.sql:ro" \
        mysql:8.0 \
        --character-set-server=utf8mb4 \
        --collation-server=utf8mb4_unicode_ci >/dev/null
else
    docker start "${CONTAINER_NAME}" >/dev/null
    docker network connect "${NETWORK_NAME}" "${CONTAINER_NAME}" 2>/dev/null || true
fi

for _ in {1..60}; do
    if docker exec "${CONTAINER_NAME}" sh -c \
        'mysqladmin ping --host=127.0.0.1 --user=root --password="$MYSQL_ROOT_PASSWORD" --silent' \
        >/dev/null 2>&1; then
        echo "MySQL is ready at cakeshop-mysql:3306 (database: cookieshop)."
        echo "Reminder: configure the CakeShop database connection before running the application."
        exit 0
    fi
    sleep 2
done

echo "MySQL did not become ready in time. Recent container logs:" >&2
docker logs --tail 50 "${CONTAINER_NAME}" >&2
exit 1
