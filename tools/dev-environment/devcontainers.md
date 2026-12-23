# Dev Containers

This repository includes a root [Dev Container](../../.devcontainer/devcontainer.json) configuration that runs any combination of the monorepo toolchains (TypeScript/Node, Bun, .NET, Rust, Lean 4, LaTeX, Docker-in-Docker) alongside an optional MongoDB service via Docker Compose.

## Prerequisites

- **Docker** with Compose v2 (Docker Desktop on Windows/macOS, or Docker Engine on Linux).
- One of the following clients:
  - **VS Code** with the **Dev Containers** extension (`ms-vscode-remote.remote-containers`).
  - **Dev Container CLI** (`@devcontainers/cli`), if you prefer working from a terminal.

## Quick start

### Using VS Code

1. Open the repository root (`offgrid-ops-monorepo`) in VS Code.
2. Open the Command Palette (`Ctrl+Shift+P` / `Cmd+Shift+P`) and run:
   **Dev Containers: Reopen in Container** (or click the prompt VS Code shows automatically).
3. Wait for the first build to complete. Docker builds `.devcontainer/Dockerfile` (using `.devcontainer/` as the build context, without copying your local repo), installs the enabled technologies, starts optional Compose services (such as `mongodb` if enabled), and runs `/usr/local/bin/post-create.sh` to clone the remote repository into the `workspace-data` Docker volume.
4. Once connected, you are inside `/workspaces/offgrid-ops-monorepo` as user `vscode` with the cloned repository, submodules, and dependencies ready.

> **Note:** Subsequent restarts reuse the existing `workspace-data` volume and do not re-clone or overwrite your in-container work. To start fresh from the remote repository, remove the volume (see [Stopping and cleanup](#stopping-and-cleanup)).

### Using the Dev Container CLI

From the repository root:

```sh
# Install once if you don't have it
npm install -g @devcontainers/cli

# Build and start the dev container + MongoDB
devcontainer up --workspace-folder .

# Open a shell inside the running container
devcontainer exec --workspace-folder . bash
```

### Selecting technologies (combining multiple in one container)

All toolchains are optional build-time flags in `.devcontainer/Dockerfile` passed through `.devcontainer/docker-compose.yml`. You can enable **any combination** of them in the same container.

Copy `.devcontainer/.env.example` to `.devcontainer/.env` (which is gitignored) and set each flag to `true` or `false`:

```sh
cp .devcontainer/.env.example .devcontainer/.env
```

Example — a container with only **TypeScript, .NET, and Lean 4** (plus MongoDB):

```dotenv
INSTALL_TS=true
INSTALL_DOTNET=true
INSTALL_RUST=false
INSTALL_BUN=false
INSTALL_LEAN=true
INSTALL_LATEX=false
INSTALL_DOCKER=false
COMPOSE_PROFILES=mongodb
```

Example — a container with only **LaTeX and Lean 4** (no Node, .NET, Rust, Docker, or MongoDB):

```dotenv
INSTALL_TS=false
INSTALL_DOTNET=false
INSTALL_RUST=false
INSTALL_BUN=false
INSTALL_LEAN=true
INSTALL_LATEX=true
INSTALL_DOCKER=false
COMPOSE_PROFILES=
```

| Variable | Default (when `.env` is absent) | Installs |
| --- | --- | --- |
| `INSTALL_TS` | `true` | Node.js (`NODE_VERSION`, default `24.21.0`), Corepack, pnpm (`PNPM_VERSION`, default `10.28.0`) |
| `INSTALL_BUN` | `true` | Bun (`latest`) |
| `INSTALL_DOTNET` | `true` | .NET SDK (`DOTNET_VERSION`, default `11.0`) + Ubuntu runtime deps (`libicu74`, `libssl3t64`, `zlib1g`) |
| `INSTALL_RUST` | `true` | Rust / Cargo via `rustup` + `build-essential` and `pkg-config` |
| `INSTALL_LEAN` | `true` | Lean 4 (`LEAN_VERSION`, default `v4.34.1`) via `elan` under `/usr/local/elan` |
| `INSTALL_LATEX` | `true` | `latexmk`, `biber`, `texlive-latex-extra`, `texlive-bibtex-extra`, `texlive-fonts-extra`, `texlive-science` |
| `INSTALL_DOCKER` | `true` | Docker-in-Docker (`docker-ce`, `docker-ce-cli`, `containerd.io`, Buildx, Compose plugin) |
| `COMPOSE_PROFILES` | _(empty — disabled)_ | Set to `mongodb` to start the `mongo:7.0` service (included in `.env.example`) |

You can also override flags per command from the CLI without editing `.env`:

```sh
INSTALL_LATEX=true INSTALL_LEAN=true INSTALL_TS=false INSTALL_DOTNET=false \
  INSTALL_RUST=false INSTALL_BUN=false INSTALL_DOCKER=false \
  devcontainer up --workspace-folder .
```

After changing `.devcontainer/.env`, rebuild the container (**Dev Containers: Rebuild Container** in VS Code, or `devcontainer up --workspace-folder . --remove-existing-container` via CLI).

> **Tip:** Each technology sits in its own Docker layer with scoped `ARG`s, so changing one flag keeps earlier layers cached.

### Rebuilding after config changes

If you change `.devcontainer/.env`, `.devcontainer/Dockerfile`, `.devcontainer/devcontainer.json`, or `.devcontainer/docker-compose.yml`:

- **VS Code**: Run **Dev Containers: Rebuild Container** from the Command Palette.
- **CLI**: Run `devcontainer up --workspace-folder . --remove-existing-container --build-no-cache` (omit `--build-no-cache` for a faster cached rebuild).

## What is included

Configuration lives in `.devcontainer/`:

| File | Purpose |
| --- | --- |
| `devcontainer.json` | Container name, forwarded ports, `postCreateCommand` / `postStartCommand`, and VS Code extensions |
| `docker-compose.yml` | Runs `devcontainer` (passing `INSTALL_*` build args) and optional `mongodb` (`mongo:7.0`, profile `mongodb`) with persistent `workspace-data` and `mongodb-data` volumes (no local bind mount) |
| `.env.example` | Template for per-technology toggles, optional version overrides, `COMPOSE_PROFILES`, and Git overrides (copy to `.devcontainer/.env`) |
| `Dockerfile` | Ubuntu 24.04 base image plus conditional layers for TS/Node/pnpm, Bun, .NET, Rust, Lean 4, LaTeX, and Docker-in-Docker, and the baked-in `/usr/local/bin/post-create.sh` bootstrap script |
| `post-create.sh` | Clones the remote repo into an empty `workspace-data` volume, initializes submodules, starts `dockerd` if installed, runs `pnpm install` / `dotnet restore` when those toolchains are installed, and prints installed tool versions |

### Toolchains and base image

- **Base OS**: `mcr.microsoft.com/devcontainers/base:ubuntu-24.04` (always includes `ca-certificates`, `curl`, `git-lfs`, `unzip`, `xz-utils`)
- **TS / Node.js / pnpm** (`INSTALL_TS`): Node.js `24.21.0`, pnpm `10.28.0` via Corepack
- **Bun** (`INSTALL_BUN`): `latest`
- **.NET SDK** (`INSTALL_DOTNET`): `11.0`
- **Rust / Cargo** (`INSTALL_RUST`): `latest` via `rustup`
- **Lean 4** (`INSTALL_LEAN`): `v4.34.1` via `elan` under `/usr/local/elan`
- **LaTeX** (`INSTALL_LATEX`): `latexmk`, `biber`, `texlive-latex-extra`, `texlive-bibtex-extra`, `texlive-fonts-extra`, `texlive-science`
- **Docker-in-Docker** (`INSTALL_DOCKER`): Docker Engine, CLI, Buildx, and Compose plugin (`privileged: true` is kept in `docker-compose.yml` so toggling requires no Compose edits)

### Preinstalled VS Code extensions

VS Code Dev Containers does not support conditional extension lists in a single `devcontainer.json`, so language extensions remain listed below. You can comment out any you do not use.

- `nrwl.angular-console`
- `dbaeumer.vscode-eslint`
- `esbenp.prettier-vscode`
- `ms-dotnettools.csharp`
- `ms-dotnettools.csdevkit`
- `rust-lang.rust-analyzer`
- `leanprover.lean4`
- `James-Yu.latex-workshop`
- `ms-azuretools.vscode-docker`

### What `post-create.sh` does

`.devcontainer/post-create.sh` is copied into the image at `/usr/local/bin/post-create.sh` (with CRLF line endings normalized to LF during build) and runs on container creation and start:

1. Normalizes ownership of `/workspaces/offgrid-ops-monorepo` to `vscode` and adds it to Git `safe.directory`.
2. Configures global Git `user.name` and `user.email` from `GIT_USER_NAME` / `GIT_USER_EMAIL` if provided, or otherwise copies them (only those two keys, leaving credential helpers untouched) from your host `~/.gitconfig` mounted read-only at `/tmp/host-gitconfig`.
3. If `/workspaces/offgrid-ops-monorepo/.git` does not exist yet, clones `GIT_REPO_URL` (default `https://github.com/adamal92/offgrid-ops.git`) with `--recurse-submodules` (and `--branch "$GIT_REPO_BRANCH"` if set) into the empty `workspace-data` volume.
4. Runs `git submodule update --init --recursive` (keeps `specs/obsidian/World-Model-Vault` initialized).
5. If `dockerd` is installed (`INSTALL_DOCKER=true`) and not yet running, starts the Docker daemon in the background (logs to `/var/log/dockerd.log`).
6. If `node` is installed (`INSTALL_TS=true`), ensures `pnpm` is active via Corepack and runs `pnpm install --frozen-lockfile`.
7. If `dotnet` is installed (`INSTALL_DOTNET=true`), runs `dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln`.
8. Prints installed versions (or `not installed`) for `node`, `pnpm`, `bun`, `dotnet`, `rustc`, `cargo`, `lean`, `lake`, `latexmk`, and `docker`.

To target a fork/branch or override Git commit identity before creating the container, set environment variables when starting Compose / Dev Container CLI:

| Variable | Default | Description |
| --- | --- | --- |
| `GIT_REPO_URL` | `https://github.com/adamal92/offgrid-ops.git` | Remote Git URL cloned into `workspace-data`. |
| `GIT_REPO_BRANCH` | _(empty — remote default branch)_ | Optional branch or tag passed to `git clone --branch`. |
| `GIT_USER_NAME` | _(copied from host `~/.gitconfig`)_ | Optional override for global Git `user.name` inside the container. |
| `GIT_USER_EMAIL` | _(copied from host `~/.gitconfig`)_ | Optional override for global Git `user.email` inside the container. |

Re-run `bash /usr/local/bin/post-create.sh` (or the individual `pnpm install` / `dotnet restore` commands) whenever dependencies change. Because the script is baked into the image, rebuild the container after editing `.devcontainer/post-create.sh`.

## Services, ports, and MongoDB

| Port | Label | Notes |
| --- | --- | --- |
| `5173` | Takeoff Vite client | Vite dev server |
| `5260` | Takeoff API | ASP.NET Core API (`SparkySparky`) |
| `27017` | MongoDB | Optional `mongo:7.0` service (`COMPOSE_PROFILES=mongodb`), persisted in volume `mongodb-data` |

### Connecting the Takeoff API to the Compose MongoDB

`.devcontainer/docker-compose.yml` sets `MONGODB_CONNECTION_STRING=mongodb://mongodb:27017` inside the `devcontainer` service. However, ASP.NET Core (`apps/takeoff/server/SparkySparky/SparkySparky/Program.cs` and `appsettings.json`) reads `MongoDb:ConnectionString` (env var `MongoDb__ConnectionString`), which defaults to `mongodb://localhost:27017`.

- If you run the Takeoff Docker Compose stack (`apps/takeoff/docker-compose.yml`), it already maps `MONGODB_CONNECTION_STRING` to `MongoDb__ConnectionString`.
- If you run the Takeoff API **directly inside the dev container**, pass `MongoDb__ConnectionString` and set the listening URL explicitly (because the Nx `serve` target passes `--no-launch-profile`):

```sh
MongoDb__ConnectionString="$MONGODB_CONNECTION_STRING" \
ASPNETCORE_URLS="http://0.0.0.0:5260" \
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:serve
```

The Takeoff client can be started in a second terminal:

```sh
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:serve
```

See the [Takeoff development guide](../../apps/takeoff/docs/development.md) for more Takeoff-specific configuration options.

## Running common tasks inside the container

```sh
# Discover projects
corepack pnpm exec nx show projects

# Build / test / lint Takeoff
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:build
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:test
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:build
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:test

# Rust projects
corepack pnpm exec nx run @offgrid-ops-monorepo/rust/rust-edge:build:rust
corepack pnpm exec nx run @offgrid-ops-monorepo/rust/rust-firmware:build:rust

# Lean formal models
corepack pnpm exec nx run @offgrid-ops-monorepo/formal-models/Lean:build
corepack pnpm exec nx run @offgrid-ops-monorepo/formal-models/Lean:check
```

See the root [README](../../README.md) for the full list of supported Nx commands.

## Stopping and cleanup

`devcontainer.json` sets `"shutdownAction": "stopCompose"`, so closing the VS Code dev container window (or stopping it) stops both `devcontainer` and `mongodb`.

Both the cloned repository (`workspace-data`) and MongoDB data (`mongodb-data`) persist across restarts. To wipe both volumes (for example, to force a clean re-clone from the remote repository and reset the database):

```sh
docker compose -f .devcontainer/docker-compose.yml down --volumes
```

## Troubleshooting

### Port `27017` is already in use

`.devcontainer/docker-compose.yml` publishes `27017:27017` on the host. If a local MongoDB service is already running on port `27017`, stop it before starting the dev container or change the host port mapping in `.devcontainer/docker-compose.yml`.

### `git clone` fails for a private repository or submodule

Because the local checkout is not mounted into the container, `git clone --recurse-submodules` requires access to `GIT_REPO_URL` and any submodule remotes. When opening via VS Code Dev Containers, VS Code forwards your host Git credential helper and SSH agent automatically; if using the CLI directly, ensure credentials or SSH agent forwarding are configured (never commit tokens into `.devcontainer/`).

If you need to re-run just the setup steps offline after cloning, run `corepack enable`, `corepack prepare pnpm@10.28.0 --activate`, `pnpm install --frozen-lockfile`, and `dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln` manually.

### First build takes a long time

With all technologies enabled by default, the initial image build downloads Ubuntu LaTeX packages, the Lean 4 toolchain, Node 24, .NET 11, Rust, Bun, and Docker-in-Docker. To speed up builds and reduce image size, copy `.devcontainer/.env.example` to `.devcontainer/.env` and disable technologies you do not need (see [Selecting technologies](#selecting-technologies-combining-multiple-in-one-container)). Subsequent builds reuse cached Docker layers and volumes.
