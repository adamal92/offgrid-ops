# Dev Containers

This repository includes a root [Dev Container](../../.devcontainer/devcontainer.json) configuration that runs the monorepo toolchain alongside a MongoDB service via Docker Compose.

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
3. Wait for the first build to complete. Docker builds `.devcontainer/Dockerfile`, installs the configured features, starts the `mongodb` service, and runs `.devcontainer/post-create.sh`.
4. Once connected, you are inside `/workspaces/offgrid-ops-monorepo` as user `vscode` with dependencies already installed and restored.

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

### Rebuilding after config changes

If you change `.devcontainer/Dockerfile`, `.devcontainer/devcontainer.json`, or `.devcontainer/docker-compose.yml`:

- **VS Code**: Run **Dev Containers: Rebuild Container** from the Command Palette.
- **CLI**: Run `devcontainer up --workspace-folder . --remove-existing-container --build-no-cache` (omit `--build-no-cache` for a faster cached rebuild).

## What is included

Configuration lives in `.devcontainer/`:

| File | Purpose |
| --- | --- |
| `devcontainer.json` | Container name, features, forwarded ports, `postCreateCommand`, and VS Code extensions |
| `docker-compose.yml` | Runs `devcontainer` and `mongodb` (`mongo:7.0`) together with a persistent `mongodb-data` volume |
| `Dockerfile` | Ubuntu 24.04 base image plus LaTeX, `git-lfs`, and Lean 4 (`v4.34.1` via `elan`) |
| `post-create.sh` | Runs once after container creation to initialize submodules, install dependencies, and print tool versions |

### Toolchains and features

- **Base OS**: `mcr.microsoft.com/devcontainers/base:ubuntu-24.04`
- **Node.js**: `24.21.0`
- **pnpm**: `10.28.0` (activated via Corepack in `post-create.sh`)
- **.NET SDK**: `11.0`
- **Rust / Cargo**: `latest`
- **Bun**: `latest`
- **Docker-in-Docker**: `latest` (`moby: true`, requires `privileged: true` in `docker-compose.yml`)
- **Lean 4**: `v4.34.1` (installed via `elan` under `/usr/local/elan`)
- **LaTeX & Git LFS**: `latexmk`, `biber`, `texlive-latex-extra`, `texlive-bibtex-extra`, `texlive-fonts-extra`, `texlive-science`, `git-lfs`

### Preinstalled VS Code extensions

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

`.devcontainer/post-create.sh` runs automatically on first creation:

1. `git submodule update --init --recursive` (initializes `specs/obsidian/World-Model-Vault`)
2. `corepack enable` and `corepack prepare pnpm@10.28.0 --activate`
3. `pnpm install --frozen-lockfile`
4. `dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln`
5. Prints installed versions for `node`, `pnpm`, `dotnet`, `rustc`, `cargo`, `lean`, `lake`, and `latexmk`.

Re-run `bash .devcontainer/post-create.sh` (or the individual `pnpm install` / `dotnet restore` commands) whenever dependencies change.

## Services, ports, and MongoDB

| Port | Label | Notes |
| --- | --- | --- |
| `5173` | Takeoff Vite client | Vite dev server |
| `5260` | Takeoff API | ASP.NET Core API (`SparkySparky`) |
| `27017` | MongoDB | `mongo:7.0` service, persisted in volume `mongodb-data` |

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

MongoDB data persists in the `mongodb-data` named volume across restarts. To wipe the database volume completely:

```sh
docker compose -f .devcontainer/docker-compose.yml down --volumes
```

## Troubleshooting

### `post-create.sh` fails on Windows (`\r` / `pipefail` error)

`.devcontainer/post-create.sh` is tracked with LF line endings in Git, but on Windows it may be checked out with CRLF if `core.autocrlf=true` is enabled (and no `.gitattributes` enforces `eol=lf` for `*.sh`). Because the working tree is bind-mounted into the Linux container, `bash .devcontainer/post-create.sh` can fail on `\r`.

Fix it in the repo checkout (e.g., convert `.devcontainer/post-create.sh` to LF) and re-run **Dev Containers: Rebuild Container** or `bash .devcontainer/post-create.sh`.

### Port `27017` is already in use

`.devcontainer/docker-compose.yml` publishes `27017:27017` on the host. If a local MongoDB service is already running on port `27017`, stop it before starting the dev container or change the host port mapping in `.devcontainer/docker-compose.yml`.

### Submodule update fails in `post-create.sh`

`post-create.sh` runs `git submodule update --init --recursive` for `specs/obsidian/World-Model-Vault`. Make sure Git credentials/SSH access to that remote are available, or run the remaining commands (`corepack enable`, `corepack prepare pnpm@10.28.0 --activate`, `pnpm install --frozen-lockfile`, `dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln`) manually if working offline.

### First build takes a long time

The initial image build downloads Ubuntu LaTeX packages, the Lean 4 toolchain, Node 24, .NET 11, Rust, Bun, and Docker-in-Docker. Subsequent starts reuse cached Docker layers and volumes.
