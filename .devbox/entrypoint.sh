#!/bin/sh
set -eu

# These are dedicated Docker volumes, never the project or host config.
# Existing volumes may have been created with a different container UID.
sudo chown -R "$(id -u):$(id -g)" "$HOME/.local" "$HOME/.config/gh"

# The config directory is temporary: start with a fresh copy on every start.
cp -RL /seed/. "$HOME/.config/opencode/"
chmod -R u+rwX "$HOME/.config/opencode"
# Preserve any host-wide instructions and add the container environment.
printf '\n\n' >> "$HOME/.config/opencode/AGENTS.md"
cat /usr/local/share/devbox/AGENTS.md >> "$HOME/.config/opencode/AGENTS.md"

git config --global credential.https://github.com.helper '!gh auth git-credential'
[ -z "${GIT_USER_NAME:-}" ] || git config --global user.name "$GIT_USER_NAME"
[ -z "${GIT_USER_EMAIL:-}" ] || git config --global user.email "$GIT_USER_EMAIL"

exec "$@"
