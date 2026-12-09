
#!/usr/bin/env bash

set -Eeuo pipefail

# Move to the project root.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "======================================"
echo "       SHOPLITE SHUTDOWN"
echo "======================================"

# 1. Check Docker availability.
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker is not running."
    exit 1
fi

echo "[OK] Docker is available."

# 2. Stop application containers in reverse order.
CONTAINERS=(
    "proxy"
    "frontend"
    "orders"
    "inventory"
    "catalog"
)

for container in "${CONTAINERS[@]}"; do

    if ! docker container inspect "$container" >/dev/null 2>&1; then
        echo "[SKIPPED] $container does not exist."
        continue
    fi

    if [[ "$(docker inspect -f '{{.State.Running}}' "$container")" == "true" ]]; then
        docker stop --time 10 "$container" >/dev/null
        echo "[STOPPED] $container"
    else
        echo "[ALREADY STOPPED] $container"
    fi

done

# 3. Keep PostgreSQL running.
echo
echo "[PRESERVED] PostgreSQL remains running."
echo "[PRESERVED] Database volume and application data are untouched."

# 4. Display final status.
echo
echo "======================================"
echo "       FINAL CONTAINER STATUS"
echo "======================================"

docker ps -a \
    --filter "name=postgres" \
    --filter "name=catalog" \
    --filter "name=inventory" \
    --filter "name=orders" \
    --filter "name=frontend" \
    --filter "name=proxy" \
    --format "table {{.Names}}\t{{.Status}}"

echo
echo "ShopLite application shutdown completed."
