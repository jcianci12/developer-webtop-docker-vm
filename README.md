# Developer Webtop Template

[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](#quick-start)
[![VS%20Code](https://img.shields.io/badge/VS%20Code-ready-007ACC?logo=visualstudiocode&logoColor=white)](#what-you-get)
[![Tailscale](https://img.shields.io/badge/Tailscale-included-242424?logo=tailscale&logoColor=white)](#what-you-get)
[![XRDP](https://img.shields.io/badge/RDP-3389-green)](#rdp-and-guacamole)

A plug-and-play development desktop in Docker with VS Code, Codex CLI, Tailscale, and XRDP.

If you want a fresh dev environment that is fast to spin up, easy to customize, and safe to publish as a template, this is it.

## Why this repo exists

- Boot a usable dev desktop in minutes, not hours
- Keep your host machine clean
- Rebuild predictably with installer scripts
- Keep project state in `./data` so recreates are painless

## What you get

- LinuxServer Webtop (Ubuntu XFCE)
- VS Code CLI in-container
- OpenAI Codex CLI
- Tailscale daemon auto-start
- XRDP server for RDP/Guacamole clients
- Pluggable installers from `./installers`

## Quick Start

1. Copy env file and set credentials:

```bash
cp .env.example .env
```

2. Edit `.env`:

- Set a strong `RDP_PASSWORD`
- Set `TZ` and optional `TITLE`
- Pick installer scripts via `INSTALL_SCRIPTS`

3. Optional bootstrap helper:

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

4. Build and run:

```bash
docker compose up -d --build
```

5. Verify tools:

```bash
docker exec dev-webtop sh -lc "code --version | sed -n '1p'; codex --version; tailscale status || true"
```

6. First-time Tailscale auth (inside container terminal):

```bash
tailscale up
```

## Testing with a bundled image

For test machines that can run Docker but should not build or pull images, put
the image archive in the repo at:

```text
image-bundles/dev-webtop-local.tar.gz
```

Create the archive on a machine with Docker access:

```bash
./scripts/save-image-bundle.sh
```

Load and run the bundled image on the test machine:

```bash
./scripts/load-image-bundle.sh
docker compose -f docker-compose.image.yml up -d
```

`docker-compose.image.yml` uses `pull_policy: never`, so Docker will only use
the loaded `dev-webtop:local` image.

## RDP and Guacamole

This compose file publishes RDP on host port `3389`:

- Host: `127.0.0.1` or your Docker host
- Port: `3389`
- Username: `${RDP_USER}`
- Password: `${RDP_PASSWORD}`

For Guacamole on the same Docker network:

- Host: `dev-webtop`
- Port: `3389`

If Guacamole is on a different Docker network:

```bash
docker network connect <network-name> dev-webtop
```

## Customize installers

Installers are selected from `.env` and run at image build time.

1. Add a script in `installers/` (example: `installers/python-tools.sh`)
2. Make it executable:

```bash
chmod +x installers/python-tools.sh
```

3. Select it in `.env`:

```bash
INSTALL_SCRIPTS=core-tools,tailscale,rdp,python-tools
```

4. Rebuild:

```bash
docker compose up -d --build
```

## Project layout

- `docker-compose.yml`: webtop service definition
- `Dockerfile`: extends LinuxServer webtop image
- `.env.example`: safe defaults and required env vars
- `installers/`: build-time package/tool installers
- `scripts/run-installers.sh`: orchestrates selected installers
- `image-bundles/`: optional committed image archive for testing
- `docker-compose.image.yml`: runs the bundled image without building or pulling
- `overrides/custom-cont-init.d/`: container init hooks (tailscaled, xrdp)
- `data/`: persistent container config/state (ignored by git)

## Publish-safe defaults

- No real secrets are committed
- `.env` is gitignored
- Runtime state in `data/` is gitignored

## Notes

- Startup is fast because installers run at image build time
- On Windows-hosted Docker, VS Code WSL prompt is suppressed via `DONT_PROMPT_WSL_INSTALL=1`

## If this saved you time

Star the repo, open an issue with your installer set, or share your fork.

That feedback is what keeps this template sharp.
