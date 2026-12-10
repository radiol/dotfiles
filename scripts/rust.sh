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

# cargo-binstall lets mise install the "cargo:" tools in
# ~/.config/mise/conf.d/dotfiles.toml from prebuilt binaries
if ! (type "cargo-binstall" >/dev/null 2>&1); then
  echo "Installing cargo-binstall"
  curl -L --proto '=https' --tlsv1.2 -sSf \
    https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh \
    >install-binstall.sh
  bash install-binstall.sh && rm install-binstall.sh
fi

echo "::endgroup::"
