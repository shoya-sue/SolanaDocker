# Solana Development Environment
# Using x86_64 platform for better Solana support
FROM --platform=linux/amd64 ubuntu:22.04

# Set environment variables to prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Install basic dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    build-essential \
    pkg-config \
    libssl-dev \
    libudev-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user
RUN useradd -m -s /bin/bash solana
USER solana
WORKDIR /home/solana

# Install Rust using rustup
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain 1.86.0
ENV PATH="/home/solana/.cargo/bin:${PATH}"

# Install Solana CLI (version 2.2.12)
# Download and install Solana from GitHub releases (x86_64)
RUN wget https://github.com/anza-xyz/agave/releases/download/v2.2.12/solana-release-x86_64-unknown-linux-gnu.tar.bz2 && \
    tar jxf solana-release-x86_64-unknown-linux-gnu.tar.bz2 && \
    rm solana-release-x86_64-unknown-linux-gnu.tar.bz2 && \
    mkdir -p /home/solana/.local/share/solana/install/active_release && \
    cp -r solana-release/* /home/solana/.local/share/solana/install/active_release/ && \
    rm -rf solana-release
ENV PATH="/home/solana/.local/share/solana/install/active_release/bin:${PATH}"

# Install NVM and Node.js
ENV NVM_DIR="/home/solana/.nvm"
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash && \
    bash -c "source $NVM_DIR/nvm.sh && nvm install 23.11.0 && nvm use 23.11.0 && nvm alias default 23.11.0"

# Install Yarn
RUN bash -c "source $NVM_DIR/nvm.sh && npm install -g yarn@1.22.1"

# Install Anchor CLI (version 0.31.1) from source
RUN bash -c "cargo install --git https://github.com/coral-xyz/anchor --tag v0.31.1 anchor-cli --locked --force"
ENV PATH="/home/solana/.cargo/bin:${PATH}"

# Create an entrypoint script to load all environments
RUN echo '#!/bin/bash\n\
# Load NVM\n\
export NVM_DIR="$HOME/.nvm"\n\
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"\n\
# Load Cargo\n\
[ -s "$HOME/.cargo/env" ] && \. "$HOME/.cargo/env"\n\
# Load Solana PATH\n\
export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"\n\
# Load AVM PATH\n\
export PATH="$HOME/.avm/bin:$PATH"\n\
# Execute command\n\
exec "$@"' > /home/solana/entrypoint.sh && chmod +x /home/solana/entrypoint.sh

# Set the entrypoint
ENTRYPOINT ["/home/solana/entrypoint.sh"]

# Set the default command to bash
CMD ["/bin/bash"]
