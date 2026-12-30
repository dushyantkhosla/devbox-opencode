HISTFILE=$HOME/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS SHARE_HISTORY
autoload -Uz compinit
compinit
PROMPT='%n:%~ %# '

printf '\nDevbox ready.\n'
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    printf '\nFirst time, sign in to GitHub:\n  gh auth login --hostname github.com --git-protocol https\n'
fi
printf '\nStart OpenCode inside the container:\n  opencode serve --hostname 0.0.0.0 --port "$OPENCODE_PORT"\n'
printf '\nConnect from another machine on your home network:\n'
printf '  opencode --server http://<home-server-ip>:%s\n' "${OPENCODE_PORT:-4096}"
printf '  or open http://<home-server-ip>:%s in a browser\n\n' "${OPENCODE_PORT:-4096}"
printf 'For Spec Driven SDLC management skills & more, run:\n'
printf '  npx skills add mattpocock/skills\n  npx skills add dietrichgebert/ponytail\n\n'
printf 'For others like uv, Pydantic AI, Playwright, Svelte, Shadcn etc. go to https://skills.sh\n\n'
