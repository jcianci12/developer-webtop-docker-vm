FROM lscr.io/linuxserver/webtop:ubuntu-xfce

SHELL ["/bin/bash", "-lc"]

ARG INSTALL_SCRIPTS=core-tools,tailscale,rdp
ENV DEBIAN_FRONTEND=noninteractive

# Build-time installer pipeline: faster container startup and deterministic tooling.
COPY installers /tmp/installers
COPY scripts/run-installers.sh /tmp/run-installers.sh
RUN chmod +x /tmp/run-installers.sh /tmp/installers/*.sh && \
    /tmp/run-installers.sh "/tmp/installers" "${INSTALL_SCRIPTS}" && \
    rm -rf /tmp/installers /tmp/run-installers.sh
