#!/usr/bin/env bash
set -euo pipefail

repo_root="${WORKSPACE_DIR:-/workspaces/offgrid-ops-monorepo}"
repo_url="${GIT_REPO_URL:-https://github.com/adamal92/offgrid-ops.git}"
repo_branch="${GIT_REPO_BRANCH:-}"

uid="$(id -u)"
gid="$(id -g)"

if [[ ! -d "$repo_root" ]]; then
  if ! mkdir -p "$repo_root" 2>/dev/null; then
    sudo -n mkdir -p "$repo_root"
  fi
fi

if [[ -n "$(find "$repo_root" \( ! -uid "$uid" -o ! -gid "$gid" \) -print -quit)" ]]; then
  if ! sudo -n chown -R "$uid:$gid" "$repo_root"; then
    echo "Unable to normalize workspace ownership for $repo_root." >&2
    echo "Configure passwordless sudo for vscode or run: sudo chown -R $uid:$gid $repo_root" >&2
    exit 1
  fi
fi

if ! git config --global --get-all safe.directory 2>/dev/null | grep -Fxq "$repo_root"; then
  git config --global --add safe.directory "$repo_root"
fi

host_gitconfig="/tmp/host-gitconfig"
git_user_name="${GIT_USER_NAME:-}"
git_user_email="${GIT_USER_EMAIL:-}"

if [[ -z "$git_user_name" ]] && ! git config --global --get user.name >/dev/null 2>&1 && [[ -f "$host_gitconfig" ]]; then
  git_user_name="$(git config --file "$host_gitconfig" --get user.name 2>/dev/null || true)"
fi
if [[ -z "$git_user_email" ]] && ! git config --global --get user.email >/dev/null 2>&1 && [[ -f "$host_gitconfig" ]]; then
  git_user_email="$(git config --file "$host_gitconfig" --get user.email 2>/dev/null || true)"
fi

if [[ -n "$git_user_name" ]]; then
  git config --global user.name "$git_user_name"
fi
if [[ -n "$git_user_email" ]]; then
  git config --global user.email "$git_user_email"
fi

if [[ ! -d "$repo_root/.git" ]]; then
  if [[ -n "$(find "$repo_root" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    echo "Refusing to clone into non-empty directory without a Git repository: $repo_root" >&2
    exit 1
  fi

  clone_args=(--recurse-submodules)
  if [[ -n "$repo_branch" ]]; then
    clone_args+=(--branch "$repo_branch")
  fi

  echo "Cloning $repo_url into $repo_root..."
  git clone "${clone_args[@]}" "$repo_url" "$repo_root"
fi

cd "$repo_root"

git submodule update --init --recursive

if command -v dockerd >/dev/null 2>&1 && ! docker info >/dev/null 2>&1; then
  echo "Starting Docker daemon..."
  sudo -n sh -c 'nohup dockerd </dev/null >/var/log/dockerd.log 2>&1 &' || true
  for _ in $(seq 1 15); do
    if docker info >/dev/null 2>&1; then
      break
    fi
    sleep 1
  done
  if ! docker info >/dev/null 2>&1; then
    echo "Warning: Docker daemon did not become ready. Check /var/log/dockerd.log." >&2
  fi
fi

if command -v node >/dev/null 2>&1; then
  if ! command -v pnpm >/dev/null 2>&1; then
    corepack enable
    corepack prepare "pnpm@${PNPM_VERSION:-10.28.0}" --activate
  fi
  if [[ -f "package.json" && -f "pnpm-lock.yaml" ]]; then
    pnpm install --frozen-lockfile
  fi
else
  echo "Skipping pnpm install (Node.js/TypeScript not installed)."
fi

if command -v dotnet >/dev/null 2>&1; then
  if [[ -f "apps/takeoff/server/SparkySparky/SparkySparky.sln" ]]; then
    dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln
  fi
else
  echo "Skipping dotnet restore (.NET SDK not installed)."
fi

echo ""
echo "Installed toolchains:"
command -v node >/dev/null 2>&1 && node --version || echo "node: not installed"
command -v pnpm >/dev/null 2>&1 && pnpm --version || echo "pnpm: not installed"
command -v bun >/dev/null 2>&1 && bun --version || echo "bun: not installed"
command -v dotnet >/dev/null 2>&1 && dotnet --version || echo "dotnet: not installed"
command -v rustc >/dev/null 2>&1 && rustc --version || echo "rustc: not installed"
command -v cargo >/dev/null 2>&1 && cargo --version || echo "cargo: not installed"
command -v lean >/dev/null 2>&1 && lean --version || echo "lean: not installed"
command -v lake >/dev/null 2>&1 && lake --version || echo "lake: not installed"
command -v latexmk >/dev/null 2>&1 && latexmk --version | head -n 1 || echo "latexmk: not installed"
command -v docker >/dev/null 2>&1 && docker --version || echo "docker: not installed"
