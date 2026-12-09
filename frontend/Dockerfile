
# Stage 1: Build React application
FROM node:22-alpine AS builder

WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install exact dependencies
RUN npm ci

# Copy frontend source
COPY . .

# Build production frontend
RUN npm run build

# Stage 2: Serve frontend using Nginx
FROM nginx:1.28-alpine

# Remove default Nginx website
RUN rm -rf /usr/share/nginx/html/*

# Copy compiled frontend files
COPY --from=builder /app/dist/ /usr/share/nginx/html/

# Expose Nginx port
EXPOSE 80

# Start Nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
