#!/bin/bash
set -e

# ─── Config ────────────────────────────────────────────────────────────────
PORT=63533
TZ="America/New_York"
OPENCLAW_GATEWAY_TOKEN="OuvKEHA3VY1dPRBRp2xcKY40q9J6GxEa"
NEXOS_API_KEY="nexos-team-e79a42c109eec8afbf79bf6139f811d7fe1c5c57a224cbf0fb8e4b37be575d1f7807dd15cfc2999ae8de9c665b9e7f2f6f1a28fdd4cada1e082ff9dea917a5f2"
WHATSAPP_NUMBER="*"
MICANCHA_SECRET="9357c146a2c0fd0ac40a4e0adaddae49"

MICANCHA_URL_PROD="http://172.17.0.1:3000"
MICANCHA_URL_DEV="http://172.17.0.1:3002"
# ────────────────────────────────────────────────────────────────────────────

TARGET="${1:-prod}"

case "$TARGET" in
  prod)
    MICANCHA_URL="$MICANCHA_URL_PROD"
    echo "▶ Target: production ($MICANCHA_URL)"
    ;;
  dev)
    MICANCHA_URL="$MICANCHA_URL_DEV"
    echo "▶ Target: dev ($MICANCHA_URL)"
    ;;
  *)
    echo "Usage: $0 [prod|dev]"
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "▶ Writing .env..."
cat > .env <<EOF
PORT=$PORT
TZ=$TZ
OPENCLAW_GATEWAY_TOKEN=$OPENCLAW_GATEWAY_TOKEN
NEXOS_API_KEY=$NEXOS_API_KEY
WHATSAPP_NUMBER=$WHATSAPP_NUMBER
MICANCHA_URL=$MICANCHA_URL
MICANCHA_SECRET=$MICANCHA_SECRET
EOF

echo "▶ Pulling latest image..."
docker compose pull

echo "▶ Stopping any container using port $PORT..."
EXISTING=$(docker ps -q --filter "publish=$PORT")
if [ -n "$EXISTING" ]; then
  docker stop $EXISTING
  docker rm $EXISTING
fi

echo "▶ Restarting container..."
docker compose down
docker compose up -d

echo "▶ Done. Container status:"
docker compose ps
