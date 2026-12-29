#!/bin/bash
# Start the app on a private-cloud server. Any failure here stops the container.
set -euo pipefail
: "${UDV_PUBLIC_URL:?}" "${DB_HOST:?}" "${DB_PASSWORD:?}" "${JWT_SECRET:?}" "${UDV_SECRET_KEY:?}"

mkdir -p "$UPLOAD_DIR" "$PROCESSED_DIR" /data/logs

# These libraries only look under HOME; the models themselves ship in the image
for d in .paddleocr .EasyOCR; do rm -rf "/data/$d"; ln -s "/opt/models/$d" "/data/$d"; done

# The dashboard is built for the desktop address; point this copy at the customer's own address
rm -rf "$FRONTEND_DIR" && cp -r /app/dashboard "$FRONTEND_DIR"
grep -rlZ 'http://localhost:7979' "$FRONTEND_DIR" | xargs -0 -r sed -i "s#http://localhost:7979#${UDV_PUBLIC_URL}#g"

# Password through the environment, so it never shows in the process list
FLYWAY_URL="jdbc:postgresql://${DB_HOST}:${DB_PORT}/${DB_NAME}" FLYWAY_USER="$DB_USER" FLYWAY_PASSWORD="$DB_PASSWORD" \
  flyway -locations=filesystem:/app/migrations -mixed=true -postgresql.transactional.lock=false \
         -connectRetries=30 -cleanDisabled=true migrate

# Access logs are off: the event stream carries the sign-in token in its address.
# Only Caddy can reach this port, so its forwarded client address is trusted.
exec uvicorn app.main:app --host 0.0.0.0 --port 7979 --no-access-log --proxy-headers --forwarded-allow-ips='*'
