
# Stage 1: Build the Go application
FROM golang:1.26.0-alpine AS builder

WORKDIR /app

# Copy Go dependency definitions
COPY go.mod go.sum ./

# Download dependencies
RUN go mod download

# Copy application source
COPY . .

# Compile a static Linux executable
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /inventory-service .

# Stage 2: Create a lightweight runtime image
FROM alpine:3.22

WORKDIR /app

# Install CA certificates for HTTPS requests
RUN apk add --no-cache ca-certificates

# Copy compiled binary from builder
COPY --from=builder /inventory-service /app/inventory-service

# Run as non-root user
RUN adduser -D -H -u 10001 appuser
USER appuser

# Inventory API port
EXPOSE 8081

# Start the application
CMD ["/app/inventory-service"]
