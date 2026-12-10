#!/bin/bash -xeu

trap 'echo "::error file=${BASH_SOURCE[0]},line=${LINENO}::Command failed: ${BASH_COMMAND}"' ERR

# ---------------------------------------------------------
# Install Rust
# ---------------------------------------------------------
echo "::group::Install Rust"

if ! (type "cargo" >/dev/null 2>&1); then
  echo "Installing Rust"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs >rustup.sh
  sh rustup.sh -y -q --no-modify-path && rm rustup.sh
  source "$HOME/.cargo/env"
fi

echo "::endgroup::"
