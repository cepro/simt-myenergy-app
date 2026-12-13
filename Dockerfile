# nginx 1.31.10-alpine3.24 (mainline), pinned by digest. Dependabot
# (docker ecosystem) refreshes the digest/version automatically.
FROM nginx:1.31.11-alpine3.24@sha256:05bbdd396baa23e1a0d84ea5d8794b5fc2ff3f1039570159041fd859d7fec96e

# Pull in Alpine security fixes released after the base image was built,
# so the deploy-time trivy gate (HIGH/CRITICAL, fixable) passes.
RUN apk upgrade --no-cache

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy Flutter web build output to nginx html directory
COPY build/web /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# nginx will run automatically as the base image's CMD
