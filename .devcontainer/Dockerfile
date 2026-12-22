FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG LEAN_VERSION=v4.34.1

ENV ELAN_HOME=/usr/local/elan \
    PATH=/usr/local/elan/bin:${PATH}

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        biber \
        ca-certificates \
        curl \
        git-lfs \
        latexmk \
        texlive-bibtex-extra \
        texlive-fonts-extra \
        texlive-latex-extra \
        texlive-science \
        unzip \
    && rm -rf /var/lib/apt/lists/* \
    && curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
        | sh -s -- -y --no-modify-path \
    && elan toolchain install "leanprover/lean4:${LEAN_VERSION}" \
    && elan default "leanprover/lean4:${LEAN_VERSION}" \
    && git lfs install --system \
    && mkdir -p /workspaces/offgrid-ops-monorepo \
    && chown vscode:vscode /workspaces/offgrid-ops-monorepo

COPY post-create.sh /usr/local/bin/post-create.sh
RUN sed -i 's/\r$//' /usr/local/bin/post-create.sh \
    && chmod +x /usr/local/bin/post-create.sh
