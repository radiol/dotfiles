#!/bin/bash -xeu

trap 'echo "::error file=${BASH_SOURCE[0]},line=${LINENO}::Command failed: ${BASH_COMMAND}"' ERR

# ---------------------------------------------------------
# Install Homebrew
# ---------------------------------------------------------
echo "::group::Homebrew"

# Check Homebrew
if ! (type "brew" >/dev/null 2>&1); then
  # Install Homebrew
  echo "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Activate Homebrew path
  if [[ -d "/opt/homebrew" ]]; then
    HOMEBREW_HOME="/opt/homebrew"
  else
    HOMEBREW_HOME="/usr/local"
  fi
  eval "$("$HOMEBREW_HOME"/bin/brew shellenv)"
fi

# ----------------------------------------------------------
# Install Brew Cask
# ----------------------------------------------------------
brew install --cask -q \
  karabiner-elements \
  wezterm

echo "::endgroup::"
