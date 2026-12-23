FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV COREPACK_HOME=/usr/local/share/corepack \
    DOTNET_ROOT=/usr/local/dotnet \
    RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    BUN_INSTALL=/usr/local/bun \
    ELAN_HOME=/usr/local/elan \
    PATH=/usr/local/dotnet:/usr/local/cargo/bin:/usr/local/bun/bin:/usr/local/elan/bin:${PATH}

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git-lfs \
        unzip \
        xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && git lfs install --system \
    && mkdir -p /workspaces/offgrid-ops-monorepo \
    && chown vscode:vscode /workspaces/offgrid-ops-monorepo

# TypeScript / Node.js / pnpm
ARG INSTALL_TS=true
ARG NODE_VERSION=24.21.0
ARG PNPM_VERSION=10.28.0
ENV PNPM_VERSION=${PNPM_VERSION}
RUN if [ "${INSTALL_TS}" = "true" ]; then \
        arch="$(dpkg --print-architecture)" \
        && case "${arch}" in \
            amd64) node_arch="x64" ;; \
            arm64) node_arch="arm64" ;; \
            *) echo "Unsupported architecture for Node.js: ${arch}" >&2; exit 1 ;; \
        esac \
        && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.xz" -o /tmp/node.tar.xz \
        && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 \
        && rm -f /tmp/node.tar.xz \
        && mkdir -p "${COREPACK_HOME}" \
        && corepack enable \
        && corepack prepare "pnpm@${PNPM_VERSION}" --activate \
        && chmod -R a+rX /usr/local/lib/node_modules \
        && chown -R vscode:vscode "${COREPACK_HOME}"; \
    else \
        echo "Skipping Node.js/TypeScript installation (INSTALL_TS=${INSTALL_TS})"; \
    fi

# Bun
ARG INSTALL_BUN=true
RUN if [ "${INSTALL_BUN}" = "true" ]; then \
        mkdir -p "${BUN_INSTALL}" \
        && curl -fsSL https://bun.sh/install | BUN_INSTALL="${BUN_INSTALL}" bash \
        && chmod -R a+rX "${BUN_INSTALL}"; \
    else \
        echo "Skipping Bun installation (INSTALL_BUN=${INSTALL_BUN})"; \
    fi

# .NET SDK
ARG INSTALL_DOTNET=true
ARG DOTNET_VERSION=11.0
RUN if [ "${INSTALL_DOTNET}" = "true" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends \
            libicu74 \
            libssl3t64 \
            zlib1g \
        && rm -rf /var/lib/apt/lists/* \
        && curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh \
        && bash /tmp/dotnet-install.sh --channel "${DOTNET_VERSION}" --install-dir "${DOTNET_ROOT}" --no-path \
        && rm -f /tmp/dotnet-install.sh \
        && ln -sf "${DOTNET_ROOT}/dotnet" /usr/local/bin/dotnet; \
    else \
        echo "Skipping .NET installation (INSTALL_DOTNET=${INSTALL_DOTNET})"; \
    fi

# Rust / Cargo
ARG INSTALL_RUST=true
RUN if [ "${INSTALL_RUST}" = "true" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends \
            build-essential \
            pkg-config \
        && rm -rf /var/lib/apt/lists/* \
        && mkdir -p "${RUSTUP_HOME}" "${CARGO_HOME}" \
        && curl -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile default \
        && chown -R vscode:vscode "${RUSTUP_HOME}" "${CARGO_HOME}"; \
    else \
        echo "Skipping Rust installation (INSTALL_RUST=${INSTALL_RUST})"; \
    fi

# Lean 4
ARG INSTALL_LEAN=true
ARG LEAN_VERSION=v4.34.1
RUN if [ "${INSTALL_LEAN}" = "true" ]; then \
        mkdir -p "${ELAN_HOME}" \
        && curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
            | sh -s -- -y --no-modify-path \
        && elan toolchain install "leanprover/lean4:${LEAN_VERSION}" \
        && elan default "leanprover/lean4:${LEAN_VERSION}" \
        && chown -R vscode:vscode "${ELAN_HOME}"; \
    else \
        echo "Skipping Lean 4 installation (INSTALL_LEAN=${INSTALL_LEAN})"; \
    fi

# LaTeX
ARG INSTALL_LATEX=true
RUN if [ "${INSTALL_LATEX}" = "true" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends \
            biber \
            latexmk \
            texlive-bibtex-extra \
            texlive-fonts-extra \
            texlive-latex-extra \
            texlive-science \
        && rm -rf /var/lib/apt/lists/*; \
    else \
        echo "Skipping LaTeX installation (INSTALL_LATEX=${INSTALL_LATEX})"; \
    fi

# Docker-in-Docker
ARG INSTALL_DOCKER=true
RUN if [ "${INSTALL_DOCKER}" = "true" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends \
            gnupg \
            iptables \
        && install -m 0755 -d /etc/apt/keyrings \
        && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
        && chmod a+r /etc/apt/keyrings/docker.asc \
        && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${VERSION_CODENAME}") stable" \
            > /etc/apt/sources.list.d/docker.list \
        && apt-get update \
        && apt-get install -y --no-install-recommends \
            containerd.io \
            docker-buildx-plugin \
            docker-ce \
            docker-ce-cli \
            docker-compose-plugin \
        && rm -rf /var/lib/apt/lists/* \
        && usermod -aG docker vscode; \
    else \
        echo "Skipping Docker-in-Docker installation (INSTALL_DOCKER=${INSTALL_DOCKER})"; \
    fi

COPY post-create.sh /usr/local/bin/post-create.sh
RUN sed -i 's/\r$//' /usr/local/bin/post-create.sh \
    && chmod +x /usr/local/bin/post-create.sh
