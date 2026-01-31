FROM --platform=$BUILDPLATFORM golang:1.24-bookworm AS builder

ARG TARGETARCH
ARG TARGETVARIANT

RUN apt-get update && apt-get install -y git

WORKDIR /src
RUN git clone --depth 1 --branch staging-client \
    https://github.com/Psiphon-Labs/psiphon-tunnel-core.git .

WORKDIR /src/ConsoleClient
RUN export GOARCH=$TARGETARCH; \
    if [ "$TARGETARCH" = "arm" ]; then \
        if [ "$TARGETVARIANT" = "v7" ]; then export GOARM=7; \
        elif [ "$TARGETVARIANT" = "v6" ]; then export GOARM=6; fi; \
    fi; \
    CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w -X main.buildDate=$(date -u +%Y-%m-%dT%H:%M:%SZ) -X main.goVersion=$(go version | cut -d' ' -f3)" -o /psiphon-tunnel-core .

FROM alpine:latest

RUN apk --no-cache add ca-certificates

COPY --from=builder /psiphon-tunnel-core /usr/local/bin/psiphon-tunnel-core
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

RUN mkdir -p /data
VOLUME ["/data"]

EXPOSE 1080 8443

ENTRYPOINT ["/entrypoint.sh"]
