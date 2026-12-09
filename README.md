# ShopLite Platform

A multi-service shopping application containerized with Docker, using Nginx as a reverse proxy and PostgreSQL for persistent data storage. The project is designed for local deployment first, followed by deployment to AWS.

## 1. Application Architecture

The application consists of six containers:

| Component | Technology | Internal Port |
|---|---|---:|
| Frontend | React, Vite, Nginx | 80 |
| Reverse Proxy | Nginx | 80 |
| Catalog Service | Node.js, Express | 3000 |
| Inventory Service | Go | 8081 |
| Orders Service | Java, Spring Boot | 8082 |
| Database | PostgreSQL 17 | 5432 |

The Nginx reverse proxy provides a single entry point for the frontend and backend APIs.

## 2. Docker Network Architecture

Three Docker bridge networks provide network segmentation:

| Network | Connected containers |
|---|---|
| `edge-net` | proxy, frontend |
| `frontend-net` | proxy, catalog, inventory, orders |
| `backend-net` | catalog, inventory, orders, postgres |

PostgreSQL is accessible only through `backend-net`. Its port is not published to the host.

## 3. Project Structure

```text
shoplite-platform/
├── catalog-service/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── package.json
│   ├── package-lock.json
│   └── src/
├── frontend/
│   ├── Dockerfile
│   ├── .dockerignore
│   └── src/
├── inventory-service/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── go.mod
│   └── main.go
├── order-service/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── pom.xml
│   └── src/
├── db/
│   └── init.sql
├── proxy/
│   ├── Dockerfile
│   └── nginx.conf
├── scripts/
│   ├── up.sh
│   └── down.sh
├── docs/
│   └── evidence/
│       └── phase1-tests.md
├── .env.example
├── .gitignore
└── README.md
```

## 4. Environment Configuration

Create your private environment file from the example:

```bash
cp .env.example .env
vim .env
```

Configure the database credentials and application settings.

Important:
- `POSTGRES_PASSWORD` and `DB_PASSWORD` must match.
- Use a strong, unique database password.
- Never commit `.env` to Git.
- `.env.example` contains placeholder values only.

## 5. Custom Docker Images

Five custom application images are used:

- `shoplite-catalog:1.0.0`
- `shoplite-inventory:1.0.0`
- `shoplite-orders:1.0.0`
- `shoplite-frontend:1.0.0`
- `shoplite-proxy:1.0.0`

PostgreSQL uses the official `postgres:17-alpine` image.

Build commands, executed from the project root:

```bash
docker build -t shoplite-catalog:1.0.0 ./catalog-service

docker build -t shoplite-inventory:1.0.0 ./inventory-service

docker build -t shoplite-orders:1.0.0 ./order-service

docker build -t shoplite-frontend:1.0.0 ./frontend

docker build -t shoplite-proxy:1.0.0 ./proxy
```

## 6. Local Deployment

The local deployment uses individual Docker containers rather than Docker Compose.

After the initial Docker networks, images, database volume, and application containers have been provisioned, use the lifecycle scripts.

### Start the application

```bash
./scripts/up.sh
```

The startup script:
1. Checks Docker availability.
2. Checks the `.env` file.
3. Checks required custom images and containers.
4. Ensures the three Docker networks exist.
5. Starts PostgreSQL and waits for readiness.
6. Starts the backend services.
7. Starts the frontend.
8. Starts the reverse proxy.

### Stop the application

```bash
./scripts/down.sh
```

The shutdown script:
1. Stops the reverse proxy.
2. Stops the frontend.
3. Stops the Orders service.
4. Stops the Inventory service.
5. Stops the Catalog service.
6. Leaves PostgreSQL running.

The scripts manage existing containers. They do not provision a completely fresh Docker host.

## 7. Accessing the Application

Local application URL:

```text
http://shoplite.test
```

The hostname must resolve to your local machine.

### API Endpoints

| Service | Endpoint |
|---|---|
| Catalog health | `/api/catalog/health` |
| Catalog products | `/api/catalog/products` |
| Inventory health | `/api/inventory/health` |
| Inventory stock | `/api/inventory/stock/1` |
| Orders health | `/api/orders/health` |
| Get orders | `/api/orders/orders` |
| Create order | `POST /api/orders/orders` |

Example order request:

```json
{
  "productId": 1,
  "quantity": 2
}
```

## 8. Database Persistence

PostgreSQL uses a named Docker volume:

```text
pgdata
```

The volume stores database files independently of the application containers.

The database is initialized using:

```text
db/init.sql
```

Application shutdown does not remove the database volume or its stored records.

## 9. Testing and Evidence

Phase 1 testing includes:

- Custom Docker image builds.
- Docker network configuration.
- Frontend and API connectivity.
- Order creation.
- Application shutdown and startup.
- PostgreSQL readiness.
- Database persistence after PostgreSQL restart.

Detailed test results are documented in:

```text
docs/evidence/phase1-tests.md
```

## 10. Deployment Roadmap

### Phase 1 — Local Docker Deployment

- Build custom Docker images.
- Create Docker networks.
- Configure PostgreSQL persistence.
- Configure Nginx reverse proxy.
- Deploy all application services.
- Create startup and shutdown scripts.
- Verify application functionality and database persistence.

### Phase 2 — AWS Deployment

Planned components:

- Amazon EC2
- Amazon ECR
- GitHub Actions
- Automated CI/CD pipeline
- Secure AWS authentication using OIDC
- Remote application deployment
- Deployment rollback

## 11. Security Considerations

- PostgreSQL is not exposed through a published host port.
- Database credentials are stored in `.env`.
- `.env` is excluded from Git.
- Backend services use segmented Docker networks.
- Custom application containers use non-root users where configured.

---

**Project:** ShopLite Platform
**Deployment approach:** Docker containers and AWS infrastructure
**Current implementation:** Phase 1 — Local Docker Deployment
