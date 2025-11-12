FROM docker:27-dind AS docker-daemon

FROM node:lts-trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN export DEBIAN_FRONTEND=noninteractive  \
    && apt update \
    && apt install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    bash \
    iptables \
    && rm -rf /var/lib/apt/lists/*

# Copy Docker binaries (client + daemon) from docker:dind stage
COPY --from=docker-daemon /usr/local/bin/docker /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/dockerd /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/docker-init /usr/local/bin/
COPY --from=docker-daemon /usr/local/libexec/docker /usr/local/libexec/docker
COPY --from=docker-daemon /usr/local/bin/dockerd-entrypoint.sh /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/docker-proxy /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/containerd /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/containerd-shim-runc-v2 /usr/local/bin/
COPY --from=docker-daemon /usr/local/bin/runc /usr/local/bin/

# Create docker group and user
RUN groupadd -r docker && useradd -m -g docker -s /bin/bash ort

COPY docker-wrapper.sh /usr/local/bin/docker-wrapper
RUN chmod +x /usr/local/bin/docker-wrapper

ENTRYPOINT ["docker-wrapper"]
CMD ["version"]
