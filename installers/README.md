# Installer Scripts

Put custom install scripts here (`*.sh`).

Rules:
- Script must be executable.
- Script runs as `root` during Docker image build.
- Script should be idempotent (safe to run repeatedly).
- Prefer `apt-get` noninteractive and clean apt lists when done.

Selected scripts are controlled by `.env`:
- `INSTALL_SCRIPTS=all`
- or `INSTALL_SCRIPTS=core-tools,tailscale,rdp,my-extra`

You can also choose during bootstrap:
- `./bootstrap.sh` (interactive)
- `./bootstrap.sh --all`
- `./bootstrap.sh --select core-tools,tailscale`
