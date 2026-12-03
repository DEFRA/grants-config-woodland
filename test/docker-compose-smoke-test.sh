#!/bin/bash
set -e

# Detect and set up container runtime (Docker or Podman)
CONTAINER_RUNTIME=""
if command -v docker &> /dev/null; then
    CONTAINER_RUNTIME="docker"
    echo "Using Docker as container runtime"
    # Test that docker actually works
    if ! docker --version &> /dev/null; then
        echo "Warning: docker command found but not working properly"
    fi
elif command -v podman &> /dev/null; then
    CONTAINER_RUNTIME="podman"
    echo "Using Podman as container runtime"
    # Test that podman actually works
    if ! podman --version &> /dev/null; then
        echo "Error: podman command found but not working properly"
        exit 1
    fi
    # Create docker function that calls podman
    docker() {
        podman "$@"
    }
else
    echo "Error: Neither docker nor podman is installed or in PATH"
    echo "Please install either Docker or Podman to run this script"
    exit 1
fi

BASE='https://github.com/DEFRA/grants-ui.git#main:'
BASE_COMPOSE=${BASE}compose.grants-ui.yml

docker compose version

# compose.land-grants.yml is left out on purpose: the woodland journey reads parcels from the
# DAL stub and never calls land-grants-api, so this stack does not pull that image.
COMPOSE_COMMAND="docker compose \
  -f ${BASE}compose.infra.yml \
  -f ${BASE_COMPOSE} \
  -f ${BASE}compose.ha.yml \
  -f ${BASE}compose.ci.yml \
  -f $(dirname "$0")/compose.localconfig.yml"

echo "Running pre-emptive volume cleanse..."
docker volume prune -f

echo "Building docker compose containers..."
eval "${COMPOSE_COMMAND} build"
echo "Starting services with docker compose..."
START_SERVICES="${COMPOSE_COMMAND} up -d --quiet-pull"
if [ "${CI}" = "true" ]; then
  START_SERVICES="yes | ${START_SERVICES}"
fi
eval "${START_SERVICES}"

echo "Waiting for services to be healthy..."
ATTEMPTS=0
MAX_ATTEMPTS=60

echo "Waiting for grants-ui service to start..."
until eval "${COMPOSE_COMMAND} ps grants-ui" | grep -q "Up"; do
    if [ ${ATTEMPTS} -eq ${MAX_ATTEMPTS} ]; then
        echo "Error: Timed out waiting for grants-ui service to start."
        eval "${COMPOSE_COMMAND} ps"
        eval "${COMPOSE_COMMAND} down -v"
        exit 1
    fi
    printf '.'
    ATTEMPTS=$(($ATTEMPTS+1))
    sleep 2
done

echo "Service started, now waiting for health check to pass..."

ATTEMPTS=0

until curl -skf https://localhost:4000/health >/dev/null 2>&1; do
    if [ ${ATTEMPTS} -eq ${MAX_ATTEMPTS} ]; then
        echo "Error: Timed out waiting for grants-ui service to be accessible."
        echo "--- Current Service Status ---"
        eval "${COMPOSE_COMMAND} ps"
        echo "--- grants-ui Service Logs ---"
        eval "${COMPOSE_COMMAND} logs grants-ui"
        echo "--- Redis Service Logs ---"
        eval "${COMPOSE_COMMAND} logs redis"
        eval "${COMPOSE_COMMAND} down"
        exit 1
    fi
    printf 'h'
    ATTEMPTS=$(($ATTEMPTS+1))
    sleep 3
done

# Health checks can pass before the config-broker update has been consumed.
# Require the expected active PA3 version, rather than accepting seeded actions.
: "${LAND_GRANTS_PA3_VERSION:?Run test/run-all-tests.sh to prepare the Land Grants config}"
if [[ ! "$LAND_GRANTS_PA3_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Error: Invalid PA3 version: $LAND_GRANTS_PA3_VERSION"
    exit 1
fi

active_pa3_version() {
    eval "${COMPOSE_COMMAND} exec -T land-grants-backend-postgres sh -c 'psql -U \"\$POSTGRES_USER\" -d \"\$POSTGRES_DB\" -tA'" <<'SQL'
SELECT semantic_version FROM actions_config
WHERE code = 'PA3' AND is_active = TRUE;
SQL
}

echo "Waiting for Land Grants API to activate PA3 $LAND_GRANTS_PA3_VERSION..."
ATTEMPTS=0
ACTIVE_PA3_VERSION=""
until [ "$ACTIVE_PA3_VERSION" = "$LAND_GRANTS_PA3_VERSION" ]; do
    if [ ${ATTEMPTS} -eq ${MAX_ATTEMPTS} ]; then
        echo "Error: Timed out waiting for PA3 $LAND_GRANTS_PA3_VERSION (active: ${ACTIVE_PA3_VERSION:-unavailable})."
        eval "${COMPOSE_COMMAND} logs --no-color --tail=100 grants-config-broker land-grants-backend"
        eval "${COMPOSE_COMMAND} down -v"
        exit 1
    fi
    ACTIVE_PA3_VERSION=$(active_pa3_version 2>/dev/null | tr -d '[:space:]') || ACTIVE_PA3_VERSION=""
    if [ "$ACTIVE_PA3_VERSION" != "$LAND_GRANTS_PA3_VERSION" ]; then
        printf 'a'
        ATTEMPTS=$(($ATTEMPTS+1))
        sleep 3
    fi
done
echo " PA3 $LAND_GRANTS_PA3_VERSION is active."

echo "All services are healthy!"
echo "Service Status:"
eval "${COMPOSE_COMMAND} ps"

if [ -n "${ACCEPTANCE_TESTS_HOOK:-}" ]; then
  echo "Running Journey Tests..."
  eval "${ACCEPTANCE_TESTS_HOOK}"
fi

eval "${COMPOSE_COMMAND} down -v"
echo ""
echo "Tests complete."
