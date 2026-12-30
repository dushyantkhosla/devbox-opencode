#!/bin/sh
set -eu

# The config directory is temporary: start with a fresh copy on every start.
cp -RL /seed/. "$HOME/.config/opencode/"
chmod -R u+rwX "$HOME/.config/opencode"
# Preserve any host-wide instructions and add the container environment.
printf '\n\n' >> "$HOME/.config/opencode/AGENTS.md"
cat /usr/local/share/devbox/AGENTS.md >> "$HOME/.config/opencode/AGENTS.md"

git config --global credential.https://github.com.helper '!gh auth git-credential'
[ -z "${GIT_USER_NAME:-}" ] || git config --global user.name "$GIT_USER_NAME"
[ -z "${GIT_USER_EMAIL:-}" ] || git config --global user.email "$GIT_USER_EMAIL"

printf '\nDevbox ready.\n'
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    printf '\nFirst time, sign in to GitHub:\n  gh auth login --hostname github.com --git-protocol https\n'
fi
printf '\nStart OpenCode inside the container:\n  opencode serve --hostname 0.0.0.0 --port "$OPENCODE_PORT"\n'
printf '\nConnect from another machine on your home network:\n'
printf '  opencode --server http://<home-server-ip>:%s\n' "${OPENCODE_PORT:-4096}"
printf '  or open http://<home-server-ip>:%s in a browser\n\n' "${OPENCODE_PORT:-4096}"
printf 'For Spec Driven SDLC management skills & more, run:\n'
printf '  npx skills add mattpocock/skills\n'
printf '  npx skills add dietrichgebert/ponytail\n\n'
printf 'For others like uv, Pydantic AI, Playwright, Svelte, Shadcn etc. go to https://skills.sh\n\n'

exec "$@"
