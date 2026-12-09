
# ShopLite — Phase 1 Test Evidence

## 1. Environment

- Project: ShopLite Microservices Application
- Phase: Phase 1 — Local Docker Deployment
- Runtime: Docker Desktop with Ubuntu WSL2
- Database: PostgreSQL 17 Alpine
- Reverse Proxy: Nginx
- Application URL: http://shoplite.test

## 2. Docker Images

The following custom application images were built successfully:

| Image | Tag |
|---|---|
| shoplite-proxy | 1.0.0 |
| shoplite-frontend | 1.0.0 |
| shoplite-catalog | 1.0.0 |
| shoplite-inventory | 1.0.0 |
| shoplite-orders | 1.0.0 |

PostgreSQL uses the official `postgres:17-alpine` image.

## 3. Docker Network Architecture

Three Docker bridge networks were created:

- `edge-net`
- `frontend-net`
- `backend-net`

Verified container attachments:

| Container | Networks |
|---|---|
| proxy | edge-net, frontend-net |
| frontend | edge-net |
| catalog | frontend-net, backend-net |
| inventory | frontend-net, backend-net |
| orders | frontend-net, backend-net |
| postgres | backend-net |

## 4. Application Tests

| Test | Expected result | Actual result |
|---|---|---|
| Website | HTTP 200 | Passed |
| Catalog products API | HTTP 200 | Passed |
| Inventory stock API | HTTP 200 | Passed |
| Orders API | HTTP 200 | Passed |
| Create order | HTTP 201 | Passed |

### 4.1 Catalog API

Endpoint:

`GET /api/catalog/products`

Returned three products:

- Keyboard — 4500
- Mouse — 1800
- Monitor — 32000

Result: HTTP 200.

### 4.2 Inventory API

Endpoint:

`GET /api/inventory/stock/1`

Response:

```json
{
  "productId": 1,
  "quantity": 18
}
```

Result: HTTP 200.

### 4.3 Order Creation

Created an order for two keyboards.

Endpoint:

`POST /api/orders/orders`

Request:

```json
{
  "productId": 1,
  "quantity": 2
}
```

Result: HTTP 201.

The order was saved with a total of 9000.

Inventory decreased from 20 to 18.

## 5. Startup and Shutdown Tests

Executed:

```bash
./scripts/down.sh
```

Verified:

- Proxy stopped.
- Frontend stopped.
- Orders stopped.
- Inventory stopped.
- Catalog stopped.
- PostgreSQL remained running and healthy.

Then executed:

```bash
./scripts/up.sh
```

Verified:

- PostgreSQL became ready.
- All five application containers restarted.
- All six application containers were running.
- Docker network attachments remained correct.
- Website and API endpoints returned HTTP 200.

Result: Passed.

## 6. PostgreSQL Persistence Test

Restarted PostgreSQL:

```bash
docker restart postgres
```

Waited for PostgreSQL readiness:

```bash
docker exec postgres pg_isready
```

Verified existing application data after restart:

- Existing order ID: 1
- Ordered product: Keyboard
- Ordered quantity: 2
- Order total: 9000
- Keyboard stock: 18

The order and inventory values remained unchanged.

Result: Passed.

## 7. Test Summary

| Area | Result |
|---|---|
| Custom Docker image builds | Passed |
| Docker network creation | Passed |
| Container startup | Passed |
| Application API tests | Passed |
| Order creation | Passed |
| Shutdown script | Passed |
| Startup script | Passed |
| PostgreSQL persistence | Passed |

## 8. Conclusion

The ShopLite application was successfully built and deployed locally using individual Docker containers, custom Docker images, three Docker bridge networks, Nginx reverse proxy, and persistent PostgreSQL storage.

The application was tested through its frontend and API endpoints. Startup, shutdown, and database persistence were also verified.

Phase 1 local deployment and the tests documented above were completed successfully.
