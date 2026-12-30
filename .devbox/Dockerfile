# syntax=docker/dockerfile:1
FROM node:24-bookworm-slim AS base

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates curl gh git nano postgresql-client ripgrep sudo tmux zsh \
    && rm -rf /var/lib/apt/lists/* \
    && npm install -g pnpm \
    && npm cache clean --force
COPY --from=ghcr.io/astral-sh/uv:0.13.1 /uv /uvx /usr/local/bin/

ARG USER_UID=1000
ARG USER_GID=1000
RUN if ! getent group "${USER_GID}" >/dev/null; then groupmod --gid "${USER_GID}" node; fi \
    && usermod --uid "${USER_UID}" --gid "${USER_GID}" --shell /bin/zsh node \
    && printf 'node ALL=(ALL) NOPASSWD:ALL\n' > /etc/sudoers.d/node \
    && chmod 0440 /etc/sudoers.d/node \
    && mkdir -p /workspace /home/node/.config/opencode /home/node/.config/gh /home/node/.local \
    && chown -R "${USER_UID}:${USER_GID}" /workspace /home/node

FROM base AS opencode-installer
RUN curl -fsSL https://opencode.ai/v2/install | bash

FROM base
ARG USER_UID=1000
ARG USER_GID=1000
COPY --from=opencode-installer /root/.opencode/bin/opencode /usr/local/bin/opencode
COPY --chown=${USER_UID}:${USER_GID} .zshrc .tmux.conf /home/node/
COPY AGENTS.md /usr/local/share/devbox/AGENTS.md
COPY entrypoint.sh /usr/local/bin/devbox-entrypoint
RUN chmod 0755 /usr/local/bin/devbox-entrypoint

USER node
ENV HOME=/home/node SHELL=/bin/zsh PATH=/home/node/.local/bin:${PATH}
WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/devbox-entrypoint"]
CMD ["sleep", "infinity"]
