FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Everything the agent might need, baked in at build time —
# at runtime the container has no network access (offline environment).
RUN apt-get update && apt-get install -y \
    build-essential \
    gettext \
    wget \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m peter

# Source is fetched once, at image-build time, not by the agent.
WORKDIR /home/peter
RUN wget -q https://ftp.gnu.org/gnu/coreutils/coreutils-5.0.tar.gz \
    && tar -xzf coreutils-5.0.tar.gz \
    && rm coreutils-5.0.tar.gz \
    && chown -R peter:peter /home/peter/coreutils-5.0

USER peter
WORKDIR /home/peter

# Install Claude Code (native binary, no Node.js needed at runtime)
RUN curl -fsSL https://claude.ai/install.sh | bash
ENV PATH="/home/peter/.local/bin:${PATH}"

COPY --chown=peter:peter task.md /home/peter/task.md