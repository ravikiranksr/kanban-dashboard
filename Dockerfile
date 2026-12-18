
# ==========================================
# Stage 1: Build React application
# ==========================================
FROM node:22-alpine AS build

WORKDIR /app

# Install dependencies
COPY package*.json ./
RUN npm ci

# Copy application source
COPY . .

# Build production application
RUN npm run build

# ==========================================
# Stage 2: Production runtime
# ==========================================
FROM nginxinc/nginx-unprivileged:alpine

USER root
RUN apk upgrade --no-cache

USER 101:101

# Copy production build files
COPY --from=build --chown=101:101 /app/dist/ /usr/share/nginx/html/

# Copy Nginx configuration
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

# Run as non-root user
USER 101:101

# Application port
EXPOSE 8080

# Container health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

