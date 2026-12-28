# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

# Pull from Docker Hub. GHCR gives Renovate no release timestamps, so Renovate
# can't enforce a minimum release age there.
FROM jdxcode/mise:2026.12.18@sha256:df972b961bd7bd70fa65602b3e0ab170921af3e541a41ae1e54f0b86f94c7760 AS mise

FROM mcr.microsoft.com/devcontainers/base:3.0.14-ubuntu26.04@sha256:e15941f70f26542ef9b0ef4bb64f88b8ecdfe8c3372e730ab6e405792805e742

# Don't install mise from its dev container feature. The feature calls GitHub's
# API without a token, so builds fail when a shared runner is rate limited.
COPY --from=mise /usr/local/bin/mise /usr/local/bin/

USER vscode
