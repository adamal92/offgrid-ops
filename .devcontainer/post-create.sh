#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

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
