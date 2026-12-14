FROM nginx:1.31.11-alpine

RUN apk upgrade --no-cache

COPY .vitepress/dist/. /usr/share/nginx/html
