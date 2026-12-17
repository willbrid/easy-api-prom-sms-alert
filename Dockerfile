# syntax=docker/dockerfile:1
# check=skip=SecretsUsedInArgOrEnv

FROM golang:1.27.5-alpine3.25 AS builder

WORKDIR /build

COPY . .

RUN go mod download

RUN GO111MODULE=on CGO_ENABLED=0 GOOS=linux go build -o easy-api-prom-sms-alert ./cmd

FROM alpine:3.25.1

RUN apk add --no-cache ca-certificates \
    && mkdir -p /etc/easy-api-prom-sms-alert/tls

COPY --from=builder --chmod=755 /build/easy-api-prom-sms-alert /usr/local/bin
COPY --from=builder --chmod=755 /build/entrypoint.sh /usr/local/bin

COPY --from=builder --chown=nobody /build/fixtures/config.default.yaml /etc/easy-api-prom-sms-alert/config.yaml
COPY --from=builder --chown=nobody /build/fixtures/tls/server.crt /etc/easy-api-prom-sms-alert/tls/server.crt
COPY --from=builder --chown=nobody /build/fixtures/tls/server.key /etc/easy-api-prom-sms-alert/tls/server.key

ENV EASY_API_PROM_SMS_ALERT_CONFIG_FILE="/etc/easy-api-prom-sms-alert/config.yaml"
ENV EASY_API_PROM_SMS_ALERT_PORT=5957
ENV EASY_API_PROM_SMS_ALERT_ENABLE_HTTPS="true"
ENV EASY_API_PROM_SMS_ALERT_CERT_FILE="/etc/easy-api-prom-sms-alert/tls/server.crt"
ENV EASY_API_PROM_SMS_ALERT_KEY_FILE="/etc/easy-api-prom-sms-alert/tls/server.key"

USER nobody
EXPOSE $EASY_API_PROM_SMS_ALERT_PORT

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]