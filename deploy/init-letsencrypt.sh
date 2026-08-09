#!/usr/bin/env bash
# One-time bootstrap for Let's Encrypt certs, run from the repo root on the
# server (same directory as docker-compose.yml) after `aligoo.uz`,
# `www.aligoo.uz` and `api.aligoo.uz` already resolve to this server's IP —
# the HTTP-01 challenge below fails otherwise.
#
# nginx refuses to start with a config that references cert files that
# don't exist, so this creates throwaway self-signed certs first, starts
# nginx, requests the real certs via the webroot challenge, then reloads
# nginx with the real ones. Standard pattern for docker-compose + certbot.
set -euo pipefail
cd "$(dirname "$0")/.."

# Each entry is a cert's primary domain (== its live/<domain>/ directory
# name, matching the ssl_certificate paths in deploy/nginx/conf.d/aligo.conf)
# and the -d flags certbot requests it with. www.aligoo.uz rides as a SAN
# on the aligoo.uz cert rather than getting its own.
DOMAINS=(aligoo.uz api.aligoo.uz)
declare -A CERT_SAN_FLAGS=(
  [aligoo.uz]="-d aligoo.uz -d www.aligoo.uz"
  [api.aligoo.uz]="-d api.aligoo.uz"
)

if [ ! -f .env ]; then
  echo "Missing .env at repo root (copy .env.example and fill it in first)." >&2
  exit 1
fi
# shellcheck disable=SC1091
source .env
: "${LETSENCRYPT_EMAIL:?Set LETSENCRYPT_EMAIL in .env first}"

echo "==> Creating throwaway self-signed certs so nginx can start"
for domain in "${DOMAINS[@]}"; do
  docker compose run --rm --entrypoint "\
    mkdir -p /etc/letsencrypt/live/$domain && \
    openssl req -x509 -nodes -newkey rsa:2048 -days 1 \
      -keyout /etc/letsencrypt/live/$domain/privkey.pem \
      -out /etc/letsencrypt/live/$domain/fullchain.pem \
      -subj '/CN=localhost'" certbot
done

echo "==> Starting nginx"
docker compose up -d nginx

echo "==> Deleting throwaway certs"
for domain in "${DOMAINS[@]}"; do
  docker compose run --rm --entrypoint "rm -rf /etc/letsencrypt/live/$domain /etc/letsencrypt/archive/$domain /etc/letsencrypt/renewal/$domain.conf" certbot
done

echo "==> Requesting real certs"
for domain in "${DOMAINS[@]}"; do
  docker compose run --rm --entrypoint "\
    certbot certonly --webroot -w /var/www/certbot \
      ${CERT_SAN_FLAGS[$domain]} --email $LETSENCRYPT_EMAIL --agree-tos --no-eff-email" certbot
done

echo "==> Reloading nginx with the real certs"
docker compose exec nginx nginx -s reload

echo "==> Done. Starting the certbot renewal loop"
docker compose up -d certbot
