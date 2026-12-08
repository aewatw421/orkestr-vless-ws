#!/bin/sh
set -e

: "${PORT:=8080}"
: "${UUID:=1a61e699-67bc-4aab-abf6-af88515085ad}"
WS_PATH="${WS_PATH:-/ws}"

echo "[init] PORT=$PORT UUID=$UUID WS_PATH=$WS_PATH"

# Render nginx config with the injected runtime PORT
envsubst '${PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# Write Xray config (VLESS + WebSocket, plain HTTP behind the edge TLS)
cat > /opt/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "listen": "127.0.0.1",
      "port": 10000,
      "protocol": "vless",
      "settings": {
        "clients": [ { "id": "${UUID}" } ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "${WS_PATH}" }
      },
      "sniffing": { "enabled": true, "destOverride": [ "http", "tls" ] }
    }
  ],
  "outbounds": [ { "protocol": "freedom", "tag": "direct" } ]
}
EOF

# Keep Xray alive (restart on crash)
( while true; do /opt/xray/xray run -c /opt/xray/config.json; echo "[xray] exited rc=$?, restarting"; sleep 2; done ) &

# nginx in foreground so the container health check always answers on PORT
exec nginx -g 'daemon off;'
