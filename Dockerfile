FROM alpine:3.20

RUN apk add --no-cache nginx gettext curl unzip ca-certificates bash

ARG XRAY_VERSION=v26.11.9
RUN curl -fsSL -o /tmp/xray.zip "https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip" \
 && mkdir -p /opt/xray \
 && unzip -o /tmp/xray.zip -d /opt/xray \
 && chmod +x /opt/xray/xray \
 && rm -f /tmp/xray.zip

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
