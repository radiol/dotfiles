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

# Install Rust Apps
if ! (type "cargo-binstall" >/dev/null 2>&1); then
  echo "Installing cargo-binstall"
  curl -L --proto '=https' --tlsv1.2 -sSf \
    https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh \
    >install-binstall.sh
  bash install-binstall.sh && rm install-binstall.sh
fi
echo "Installing Rust Apps"
cargo-binstall -q -y --only-signed --locked \
  bp \
  cargo-deny \
  cargo-release \
  cargo-sweep \
  cargo-update \
  eza \
  git-delta \
  xcp \
  zoxide

# These publish unsigned binaries only, so --only-signed would build them
# from source, which is slow (especially on macOS). Take them from the
# project's own GitHub releases instead; without the compile strategy a
# missing binary fails the install rather than falling back to a slow build.
cargo-binstall -q -y --locked --strategies crate-meta-data \
  sheldon \
  starship \
  topgrade

echo "::endgroup::"
