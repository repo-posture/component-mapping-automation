# Build stage
FROM node:16-alpine as build

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy the rest of the code
COPY . .

# Build the app
RUN npm run build

# Production stage
FROM nginx:stable-alpine

# Copy built assets from the build stage
COPY --from=build /app/build /usr/share/nginx/html

# Add nginx config (optional, using default for now)
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# Run nginx as the unprivileged "nginx" user: listen on 8080, keep the pid file
# in /tmp, and give that user ownership of the paths nginx writes to.
RUN sed -i 's/\(listen[^;]*[ :]\)80;/\18080;/' /etc/nginx/conf.d/default.conf \
    && sed -i -e '/^user /d' -e 's#^pid .*#pid /tmp/nginx.pid;#' /etc/nginx/nginx.conf \
    && chown -R nginx:nginx /var/cache/nginx /var/log/nginx /etc/nginx/conf.d

# Expose unprivileged port 8080
EXPOSE 8080

# Drop root privileges
USER nginx

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
