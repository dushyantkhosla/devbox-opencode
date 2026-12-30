# Devbox image

The image provides Node, pnpm, uv, Git, GitHub CLI, PostgreSQL client tools,
tmux and plain Zsh. Use uv to install the Python version a project needs.
Playwright and its browsers are not baked in; install them when needed.

The `node` user has passwordless sudo. Runtime package installs are lost when
the container is recreated. The project at `/workspace` is writable.

OpenCode configuration is copied from the read-only host seed on every start;
container-side configuration edits are temporary. OpenCode state and GitHub
CLI authentication are stored in named volumes.
