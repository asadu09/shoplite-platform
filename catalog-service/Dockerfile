
# Use Node.js 22 on Alpine Linux
FROM node:22-alpine

# Set application directory
WORKDIR /app

# Set production environment
ENV NODE_ENV=production

# Copy dependency definitions
COPY package*.json ./

# Install production dependencies
RUN npm ci --omit=dev

# Copy application source code
COPY --chown=node:node src/ ./src/

# Run as a non-root user
USER node

# Document the application port
EXPOSE 3000

# Start the Catalog Service
CMD ["node", "src/index.js"]
