# Psiphon Tunnel Core Docker

A multi-arch Dockerized setup for [Psiphon Tunnel Core](https://github.com/Psiphon-Labs/psiphon-tunnel-core).

## Quick Start

### 1. Create a docker-compose.yml
Create a file named `docker-compose.yml` with the following content:

```yaml
services:
  psiphon:
    image: ghcr.io/0xf00f00/psiphon-tunnel-core-docker:latest
    container_name: psiphon
    restart: unless-stopped
    ports:
      - "1080:1080"  # SOCKS5 Proxy
      - "8443:8443"  # HTTP Proxy
    environment:
      - EGRESS_REGION=US  # Optional: Set preferred country
    volumes:
      - psiphon_data:/data

volumes:
  psiphon_data:
```

### 2. Start the container
Run the following command in the same directory:

```bash
docker-compose up -d
```

### 3. Verify Connection
Test your proxy using standard `curl` commands:

```bash
# Test SOCKS5 Proxy
curl --socks5-hostname 127.0.0.1:1080 https://httpbin.org/ip

# Test HTTP Proxy
curl --proxy http://127.0.0.1:8443 https://httpbin.org/ip
```

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `SOCKS_PORT` | `1080` | Internal SOCKS5 proxy port. |
| `HTTP_PORT` | `8443` | Internal HTTP proxy port. |
| `EGRESS_REGION` | (empty) | Preferred exit country (e.g., `US`, `GB`, `CA`). |
| `TARGET_SERVER_ENTRY` | (empty) | Focus on a specific server entry (Hex). |
| `PSIPHON_CHANNEL_ID` | `FFFF...` | Propagation channel ID. |
| `PSIPHON_SPONSOR_ID` | `FFFF...` | Sponsor ID. |

> [!TIP]
> To use this proxy on other devices in your network, ensure the `docker-compose.yml` binds the ports to `0.0.0.0` (default) and your firewall allows traffic on ports `1080` and `8443`.

## Pulling the Image
Images are hosted on GHCR:
```bash
docker pull ghcr.io/0xf00f00/psiphon-tunnel-core-docker:latest
```

## Building Locally
If you want to build the native binary for your specific architecture:

```bash
docker build -t psiphon-local .
```

For multi-arch builds using buildx:
```bash
docker buildx build --platform linux/amd64,linux/arm64,linux/arm/v7 -t psiphon-multiarch .
```

## License

This project is licensed under the **GNU General Public License v3.0**. See the [LICENSE](LICENSE) file for details.

This project packages the [Psiphon Tunnel Core](https://github.com/Psiphon-Labs/psiphon-tunnel-core), which is also licensed under the **GNU General Public License v3.0**.
