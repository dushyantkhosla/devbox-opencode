# OpenCode devbox

A Docker development environment for OpenCode. The project is mounted
read/write at `/workspace`; Docker's socket and the host home directory are
not mounted. The container runs as `node` with passwordless sudo.

The image includes Node, pnpm, uv, Git, GitHub CLI, Debian's PostgreSQL
client tools, tmux and plain Zsh. Python is installed by uv when a project
needs it. Playwright and its browsers are not included.

## Start

The host directory `~/.config/opencode` must exist and be readable by Docker.
Copy `devbox.compose.yml` and `.devbox/` to a project, then:

```sh
docker compose -f devbox.compose.yml up --build -d
docker compose -f devbox.compose.yml exec opencode-devbox tmux new-session -A -s dev
```

Guidance appears when an interactive Zsh shell starts, including inside tmux.

In the container, sign into GitHub once per Compose project's `gh-config`
volume:

```sh
gh auth login --hostname github.com --git-protocol https
```

Git uses the GitHub CLI credential helper. Authentication is stored in the
`gh-config` volume, which survives container recreation. Set Git identity with
`GIT_USER_NAME` and `GIT_USER_EMAIL` in the Compose environment, or configure
it in each project's Git configuration.

Run the server in tmux when needed. It is not started automatically:

```sh
opencode serve --hostname 0.0.0.0 --port "$OPENCODE_PORT"
```

From another machine on your home network, connect with
`opencode --server http://<home-server-ip>:4096`, or open that address in a
browser. Replace `4096` with `OPENCODE_PORT` if you changed it. When away,
connect to your home network with WireGuard first. Set
`OPENCODE_SERVER_PASSWORD` in the Compose environment if authentication is
desired.

## Configuration and persistence

- The host's `~/.config/opencode` is mounted read-only at `/seed`. At each
  container start its contents are copied into a writable temporary config
  directory. Changes made inside the container disappear on restart; change
  the host config for lasting updates. Host changes appear after restart.
- The image's `.devbox/AGENTS.md` is appended to the copied global
  `AGENTS.md` at startup, preserving any host-wide instructions. Rebuild the
  image after changing the devbox instructions.
- The entire seed remains readable inside the container. The copy follows
  symlinks, so their targets must be accessible from inside the container;
  links to host paths outside the mount may fail.
- `opencode-data` persists `~/.local`, including OpenCode state and auth;
  `gh-config` persists GitHub CLI authentication. `down -v` deletes these
  volumes, but not the workspace or host configuration.
- At startup the devbox sets ownership of those two volume directories to the
  container user, including their contents. It does not change the workspace or
  the read-only host configuration.
- Previous versions used `opencode-config` and `agent-skills` volumes. They
  are no longer mounted or automatically deleted; copy out any container-only
  changes you want to keep. Skills should be in the synced host config.
- `HOST_WORKSPACE` selects a project from a central checkout. Use a distinct
  Compose project name and port for each project, for example:

  ```sh
  export HOST_WORKSPACE=/path/to/project OPENCODE_PORT=4097
  docker compose -p myproject -f devbox.compose.yml up --build -d
  docker compose -p myproject -f devbox.compose.yml exec opencode-devbox tmux new-session -A -s dev
  ```

  Keep those variables and the same project name for subsequent Compose
  commands. Each Compose project has its own state and GitHub login volumes.

- Compose prefixes the container and default network with the project name,
  for example `myproject-opencode-devbox-1` and `myproject_default`. To use
  project services such as PostgreSQL, start both Compose files with the same
  project name and attach the services to the default network:

  ```sh
  docker compose -p myproject -f compose.yml -f devbox.compose.yml up -d --build
  ```

  The devbox can then reach those services by their Compose service names.
  If a service declares its own networks, explicitly attach it to `default`
  too. Using both files together also handles a project that customizes its
  default network.
- `HOST_UID` and `HOST_GID` default to 1000. Match the host IDs when needed for
  bind-mount ownership, particularly on native Linux.
