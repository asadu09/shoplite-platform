
#!/usr/bin/env bash

set -Eeuo pipefail

# Move to the project root, regardless of where this script is executed.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

# Application configuration
NETWORKS=("edge-net" "frontend-net" "backend-net")

CONTAINERS=(
    "postgres"
    "catalog"
    "inventory"
    "orders"
    "frontend"
    "proxy"
)

echo "======================================"
echo "       SHOPLITE STARTUP"
echo "======================================"

# 1. Check Docker availability
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker is not running."
    exit 1
fi

echo "[OK] Docker is available."

# 2. Check environment file
if [[ ! -f .env ]]; then
    echo "ERROR: .env file not found."
    echo "Create .env using .env.example first."
    exit 1
fi

echo "[OK] Environment file found."

# 3. Check required images
IMAGES=(
    "shoplite-proxy:1.0.0"
    "shoplite-frontend:1.0.0"
    "shoplite-catalog:1.0.0"
    "shoplite-inventory:1.0.0"
    "shoplite-orders:1.0.0"
)

for image in "${IMAGES[@]}"; do
    if ! docker image inspect "$image" >/dev/null 2>&1; then
        echo "ERROR: Required image missing: $image"
        exit 1
    fi
done

echo "[OK] All required images exist."

# 4. Create missing networks
for network in "${NETWORKS[@]}"; do
    if ! docker network inspect "$network" >/dev/null 2>&1; then
        docker network create "$network" >/dev/null
        echo "[CREATED] Network: $network"
    else
        echo "[EXISTS] Network: $network"
    fi
done

# 5. Check required containers exist
for container in "${CONTAINERS[@]}"; do
    if ! docker container inspect "$container" >/dev/null 2>&1; then
        echo "ERROR: Container '$container' does not exist."
        echo "Create the application containers before using this script."
        exit 1
    fi
done

echo "[OK] All six application containers exist."

# 6. Start PostgreSQL first
docker start postgres >/dev/null 2>&1 || true

echo "[STARTED] PostgreSQL"

# Wait until PostgreSQL accepts connections
echo "[WAIT] Waiting for PostgreSQL..."

for attempt in {1..30}; do
    if docker exec postgres pg_isready >/dev/null 2>&1; then
        echo "[OK] PostgreSQL is ready."
        break
    fi

    if [[ "$attempt" -eq 30 ]]; then
        echo "ERROR: PostgreSQL did not become ready."
        exit 1
    fi

    sleep 2
done

# 7. Start backend services
for container in catalog inventory orders; do
    docker start "$container" >/dev/null 2>&1 || true
    echo "[STARTED] $container"
done

# 8. Start frontend
docker start frontend >/dev/null 2>&1 || true
echo "[STARTED] frontend"

# 9. Start reverse proxy
docker start proxy >/dev/null 2>&1 || true
echo "[STARTED] proxy"

# 10. Display final status
echo
echo "======================================"
echo "       SHOPLITE CONTAINER STATUS"
echo "======================================"

docker ps --filter "name=postgres" \
          --filter "name=catalog" \
          --filter "name=inventory" \
          --filter "name=orders" \
          --filter "name=frontend" \
          --filter "name=proxy" \
          --format "table {{.Names}}\t{{.Status}}\t{{.Networks}}"

echo
echo "ShopLite startup sequence completed."
echo "Website: http://shoplite.test"
