#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! git config --global --get-all safe.directory 2>/dev/null | grep -Fxq "$repo_root"; then
  git config --global --add safe.directory "$repo_root"
fi

uid="$(id -u)"
gid="$(id -g)"
if [[ -n "$(find "$repo_root" \( ! -uid "$uid" -o ! -gid "$gid" \) -print -quit)" ]]; then
  if ! sudo -n chown -R "$uid:$gid" "$repo_root"; then
    echo "Unable to normalize workspace ownership for $repo_root." >&2
    echo "Configure passwordless sudo for vscode or run: sudo chown -R $uid:$gid $repo_root" >&2
    exit 1
  fi
fi

cd "$repo_root"

git submodule update --init --recursive
corepack enable
corepack prepare pnpm@10.28.0 --activate
pnpm install --frozen-lockfile
dotnet restore apps/takeoff/server/SparkySparky/SparkySparky.sln

node --version
pnpm --version
dotnet --version
rustc --version
cargo --version
lean --version
lake --version
latexmk --version | head -n 1
