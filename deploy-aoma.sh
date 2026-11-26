#!/bin/bash
# Deploy the TJM Heritage static site on aoma behind Coolify's Traefik proxy.
set -e
cd /data/tjm-heritage/site
docker build -t tjm-heritage:latest .
docker rm -f tjm-heritage 2>/dev/null || true
docker run -d --name tjm-heritage --restart unless-stopped --network coolify \
  --label 'traefik.enable=true' \
  --label 'traefik.docker.network=coolify' \
  --label 'traefik.http.routers.tjmheritage.rule=Host(`tjmheritage.org`) || Host(`www.tjmheritage.org`)' \
  --label 'traefik.http.routers.tjmheritage.entrypoints=https' \
  --label 'traefik.http.routers.tjmheritage.tls=true' \
  --label 'traefik.http.routers.tjmheritage.tls.certresolver=letsencrypt' \
  --label 'traefik.http.services.tjmheritage.loadbalancer.server.port=80' \
  --label 'traefik.http.routers.tjmheritage-http.rule=Host(`tjmheritage.org`) || Host(`www.tjmheritage.org`)' \
  --label 'traefik.http.routers.tjmheritage-http.entrypoints=http' \
  --label 'traefik.http.routers.tjmheritage-http.middlewares=tjm-redirect' \
  --label 'traefik.http.middlewares.tjm-redirect.redirectscheme.scheme=https' \
  --label 'traefik.http.middlewares.tjm-redirect.redirectscheme.permanent=true' \
  tjm-heritage:latest
docker ps --filter name=tjm-heritage --format '{{.Names}} {{.Status}}'
