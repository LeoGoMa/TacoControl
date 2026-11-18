#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
# Git Bash convierte las rutas de los -v si no se apaga esto
export MSYS_NO_PATHCONV=1
RUTA=$(pwd -W 2>/dev/null || pwd)

red() {
    docker network inspect tacocontrol-net > /dev/null 2>&1 || docker network create tacocontrol-net > /dev/null
}

esperar() {
    for i in $(seq 1 60); do
        if "$@" > /dev/null 2>&1; then
            return 0
        fi
        sleep 2
    done
    echo "No respondió a tiempo: $*"
    exit 1
}

db() {
    red
    if docker container inspect tacocontrol-db > /dev/null 2>&1; then
        docker start tacocontrol-db > /dev/null
    else
        docker run -d --name tacocontrol-db --network tacocontrol-net --env-file .env \
            -p 5432:5432 -v "$RUTA/sql:/docker-entrypoint-initdb.d:ro" postgres:17 > /dev/null
    fi
    # Por TCP, porque el servidor temporal que carga sql/ solo escucha por socket
    esperar docker exec tacocontrol-db pg_isready -h localhost -U tacocontrol -d tacocontrol
    echo "Base lista en localhost:5432"
}

api() {
    red
    docker build -t tacocontrol-api .
    docker rm -f tacocontrol-api > /dev/null 2>&1 || true
    docker run -d --name tacocontrol-api --network tacocontrol-net --env-file .env \
        -e DB_HOST=tacocontrol-db -p 18080:8080 tacocontrol-api > /dev/null
    esperar curl -fs http://localhost:18080/health
    echo "API lista en http://localhost:18080"
}

down() {
    docker rm -f -v tacocontrol-api tacocontrol-db > /dev/null 2>&1 || true
    docker network rm tacocontrol-net > /dev/null 2>&1 || true
}

case "$1" in
    db) db ;;
    api) api ;;
    down) down ;;
    reset-db)
        docker rm -f -v tacocontrol-db > /dev/null 2>&1 || true
        db
        ;;
    *)
        echo "Uso: bash pruebas/local.sh db|api|down|reset-db"
        exit 1
        ;;
esac
