# orkestr-vless-ws

VLESS + WebSocket + TLS proxy for deployment on orkestr (https://orkestr.eu).

- The container serves a health endpoint on `/` and a VLESS-over-WebSocket endpoint on `/ws`.
- TLS is terminated by the orkestr edge (`{project}.orkestr.run`).
- `PORT` is injected by orkestr; `UUID` can be overridden via env vars.

Client share link (Clash / v2rayN / NekoBox):

```
vless://UUID@PROJECT.orkestr.run:443?encryption=none&security=tls&sni=PROJECT.orkestr.run&type=ws&host=PROJECT.orkestr.run&path=%2Fws#orkestr
```
