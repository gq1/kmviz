#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/tlemane/kmindex"
REPO_DIR="${1:-$HOME/kmindex}"

echo "Installing system dependencies..."
sudo apt update
sudo apt install -y \
   git \
   cmake \
   gcc \
   g++ \
   make \
   libboost-all-dev \
   libbz2-dev

if [[ -d "$REPO_DIR/.git" ]]; then
   echo "Repository exists at $REPO_DIR; updating..."
   git -C "$REPO_DIR" fetch --all --tags
   git -C "$REPO_DIR" pull --ff-only
   git -C "$REPO_DIR" submodule update --init --recursive
else
   echo "Cloning repository into $REPO_DIR..."
   git clone --recursive "$REPO_URL" "$REPO_DIR"
fi

cd "$REPO_DIR"

echo "cmake version:"
cmake --version
echo "gcc version:"
gcc --version

echo "Running kmindex installer..."
./install.sh

BIN_DIR="$REPO_DIR/kmindex_install/bin"
if [[ -x "$BIN_DIR/kmindex" && -x "$BIN_DIR/kmindex-server" ]]; then
   echo "Linking binaries into /usr/local/bin..."
   sudo ln -sf "$BIN_DIR/kmindex" /usr/local/bin/kmindex
   sudo ln -sf "$BIN_DIR/kmindex-server" /usr/local/bin/kmindex-server
else
   echo "Expected binaries were not found in $BIN_DIR"
   echo "Build may have failed or output path changed."
   exit 1
fi

echo "kmindex installation script finished."