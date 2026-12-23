# OffgridOpsMonorepo

Main Monorepo Index File: [DOCUMENTATION INDEX](DOCUMENTATION_INDEX.md)

## Supported Nx commands

Use `corepack pnpm exec nx <command>` for workspace-level operations and
`corepack pnpm exec nx run <project>:<target>` for a specific project target.
Project names containing `/` or `@` must be passed as shown below.

Workspace discovery and project graph:

```sh
corepack pnpm exec nx show projects
corepack pnpm exec nx show project @offgrid-ops-monorepo/takeoff-client
corepack pnpm exec nx graph
```

Run tasks across supported projects:

```sh
# Takeoff client
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:build
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:test
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:lint
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-client:serve

# Takeoff server
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:build
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:test
corepack pnpm exec nx run @offgrid-ops-monorepo/takeoff-server:serve

# Edger
corepack pnpm exec nx run @offgrid-ops-monorepo/edger:build
corepack pnpm exec nx run @offgrid-ops-monorepo/edger:test
corepack pnpm exec nx run @offgrid-ops-monorepo/edger:lint
corepack pnpm exec nx run @offgrid-ops-monorepo/edger:serve

# Edger end-to-end tests
corepack pnpm exec nx run @offgrid-ops-monorepo/edger-e2e:e2e

# Rust projects
corepack pnpm exec nx run @offgrid-ops-monorepo/rust/rust-edge:build:rust
corepack pnpm exec nx run @offgrid-ops-monorepo/rust/rust-firmware:build:rust

# Lean formal models
corepack pnpm exec nx run @offgrid-ops-monorepo/formal-models/Lean:build
corepack pnpm exec nx run @offgrid-ops-monorepo/formal-models/Lean:check
corepack pnpm exec nx run @offgrid-ops-monorepo/formal-models/Lean:clean
```

For a batch of projects, use Nx run-many:

```sh
corepack pnpm exec nx run-many -t build
corepack pnpm exec nx run-many -t test
corepack pnpm exec nx run-many -t lint --projects=@offgrid-ops-monorepo/takeoff-client,@offgrid-ops-monorepo/edger,@offgrid-ops-monorepo/edger-e2e
```

Available targets vary by project. Run `nx show project <project-name>` or
`nx show projects` to confirm targets in the current workspace.

## Takeoff-33.50

Takeoff-33.50 is integrated at `apps/takeoff` as a Git subtree. Its original
commit history remains available in this repository, and all original branches
and tags are preserved as read-only `takeoff/*` refs.

Common commands:

```sh
corepack pnpm exec nx show projects
corepack pnpm exec nx build @offgrid-ops-monorepo/takeoff-client
corepack pnpm exec nx test @offgrid-ops-monorepo/takeoff-client
corepack pnpm exec nx build @offgrid-ops-monorepo/takeoff-server
corepack pnpm exec nx test @offgrid-ops-monorepo/takeoff-server
corepack pnpm exec nx serve @offgrid-ops-monorepo/takeoff-server
```

## Dev Container

The root dev container (`.devcontainer/`) supports optional, composable
installations of Node 24/pnpm, Bun, .NET 11, Rust/Cargo, Lean 4, LaTeX,
Docker-in-Docker, and an optional `mongo:7.0` service. Copy
`.devcontainer/.env.example` to `.devcontainer/.env` and set any combination of
`INSTALL_*` flags (and `COMPOSE_PROFILES=mongodb`) to choose what is installed
in the same container.

To use it, open the repository in VS Code with the Dev Containers extension and
run **Dev Containers: Reopen in Container** (or use `devcontainer up
--workspace-folder .` from the CLI). The container clones the remote repository
(`https://github.com/adamal92/offgrid-ops.git`) into a named Docker volume
(`workspace-data`) rather than mounting or copying your local checkout. On first
creation, `/usr/local/bin/post-create.sh` clones the repo with submodules and
runs dependency setup only for the toolchains installed in the container.

See [Dev Containers guide](tools/dev-environment/devcontainers.md) for full
setup instructions, technology toggles, ports, MongoDB connection notes, CLI
usage, and troubleshooting.


<a alt="Nx logo" href="https://nx.dev" target="_blank" rel="noreferrer"><img src="https://raw.githubusercontent.com/nrwl/nx/master/images/nx-logo.png" width="45"></a>

---

✨ Your new, shiny [Nx workspace](https://nx.dev) is ready ✨.

[Learn more about this workspace setup and its capabilities](https://nx.dev/nx-api/js?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects) or run `npx nx graph` to visually explore what was created. Now, let's get you up to speed!

## Generate a library

```sh
npx nx g @nx/js:lib packages/pkg1 --publishable --importPath=@my-org/pkg1
```

## Run tasks

To build the library use:

```sh
npx nx build pkg1
```

To run any task with Nx use:

```sh
npx nx <target> <project-name>
```

These targets are either [inferred automatically](https://nx.dev/concepts/inferred-tasks?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects) or defined in the `project.json` or `package.json` files.

[More about running tasks in the docs &raquo;](https://nx.dev/features/run-tasks?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

## Versioning and releasing

To version and release the library use

```
npx nx release
```

Pass `--dry-run` to see what would happen without actually releasing the library.

[Learn more about Nx release &raquo;](https://nx.dev/features/manage-releases?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

## Keep TypeScript project references up to date

Nx automatically updates TypeScript [project references](https://www.typescriptlang.org/docs/handbook/project-references.html) in `tsconfig.json` files to ensure they remain accurate based on your project dependencies (`import` or `require` statements). This sync is automatically done when running tasks such as `build` or `typecheck`, which require updated references to function correctly.

To manually trigger the process to sync the project graph dependencies information to the TypeScript project references, run the following command:

```sh
npx nx sync
```

You can enforce that the TypeScript project references are always in the correct state when running in CI by adding a step to your CI job configuration that runs the following command:

```sh
npx nx sync:check
```

[Learn more about nx sync](https://nx.dev/reference/nx-commands#sync)

## Set up CI!

### Step 1

To connect to Nx Cloud, run the following command:

```sh
npx nx connect
```

Connecting to Nx Cloud ensures a [fast and scalable CI](https://nx.dev/ci/intro/why-nx-cloud?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects) pipeline. It includes features such as:

- [Remote caching](https://nx.dev/ci/features/remote-cache?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [Task distribution across multiple machines](https://nx.dev/ci/features/distribute-task-execution?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [Automated e2e test splitting](https://nx.dev/ci/features/split-e2e-tasks?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [Task flakiness detection and rerunning](https://nx.dev/ci/features/flaky-tasks?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

### Step 2

Use the following command to configure a CI workflow for your workspace:

```sh
npx nx g ci-workflow
```

[Learn more about Nx on CI](https://nx.dev/ci/intro/ci-with-nx#ready-get-started-with-your-provider?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

## Install Nx Console

Nx Console is an editor extension that enriches your developer experience. It lets you run tasks, generate code, and improves code autocompletion in your IDE. It is available for VSCode and IntelliJ.

[Install Nx Console &raquo;](https://nx.dev/getting-started/editor-setup?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

## Useful links

Learn more:

- [Learn more about this workspace setup](https://nx.dev/nx-api/js?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [Learn about Nx on CI](https://nx.dev/ci/intro/ci-with-nx?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [Releasing Packages with Nx release](https://nx.dev/features/manage-releases?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
- [What are Nx plugins?](https://nx.dev/concepts/nx-plugins?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)

And join the Nx community:

- [Discord](https://go.nx.dev/community)
- [Follow us on X](https://twitter.com/nxdevtools) or [LinkedIn](https://www.linkedin.com/company/nrwl)
- [Our Youtube channel](https://www.youtube.com/@nxdevtools)
- [Our blog](https://nx.dev/blog?utm_source=nx_project&utm_medium=readme&utm_campaign=nx_projects)
