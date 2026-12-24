FROM node:20-alpine AS build
ENV NODE_OPTIONS=--dns-result-order=ipv4first
WORKDIR /app
COPY package*.json ./
RUN npm config set fetch-retries 5 \
 && npm config set fetch-retry-mintimeout 20000 \
 && npm config set fetch-timeout 300000 \
 && npm ci
COPY . .
RUN npm run build

FROM nginx:stable-alpine
ARG CACHE_BUST=0
RUN apk upgrade --no-cache
USER appuser
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
