#!/bin/bash -xeu

trap 'echo "::error file=${BASH_SOURCE[0]},line=${LINENO}::Command failed: ${BASH_COMMAND}"' ERR

# ---------------------------------------------------------
# Install Mise
# ---------------------------------------------------------
echo "::group::Install Mise"

# Check if Mise is already installed
if type "mise" >/dev/null 2>&1; then
  echo "Mise is already installed"
else
  # Install Mise
  echo "Installing Mise"
  curl https://mise.run | sh
fi

echo "::endgroup::"

# ---------------------------------------------------------
# Install tools via Mise
# ---------------------------------------------------------
echo "::group::Install tools via Mise"

# Use full path since PATH may not include mise yet
MISE="${HOME}/.local/bin/mise"

# Install the tools in ~/.config/mise/conf.d/dotfiles.toml (and any
# machine-specific ones in ~/.config/mise/config.toml)
"${MISE}" install

# Let the install scripts that run after this one (udevgothic.sh) find the
# tools
export PATH="${XDG_DATA_HOME:-${HOME}/.local/share}/mise/shims:${PATH}"

"${MISE}" exec bat -- bat cache --build

echo "::endgroup::"
