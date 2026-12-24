#!/bin/bash -xeu

trap 'echo "::error file=${BASH_SOURCE[0]},line=${LINENO}::Command failed: ${BASH_COMMAND}"' ERR

# ---------------------------------------------------------
# Install apps for Ubuntu
# ---------------------------------------------------------
echo "::group::Ubuntu Install Apps"

echo "Installing apps for Ubuntu"
sudo apt update -qq
# CI runners are thrown away after each run, so upgrading them only costs time
if [ -z "${CI:-}" ]; then
  sudo apt upgrade -y -qq
fi
sudo apt install -y -qq \
    build-essential \
    curl \
    file \
    language-pack-ja \
    procps \
    unzip \
    wget \
    zsh &&
  sudo apt autoclean -qq

# Make zsh the login shell unless some zsh already is. Switch to the apt
# one: it is listed in /etc/shells, unlike the Homebrew one
login_shell="$(getent passwd "$(id -un)" | cut -d: -f7)"
if [ "${login_shell##*/}" != "zsh" ]; then
  echo "Setting zsh as the login shell"
  sudo chsh -s /usr/bin/zsh "$(id -un)"
fi

# Install wezterm for ubuntu
echo "Installing wezterm for Ubuntu"
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list
sudo apt update -qq && sudo apt install -y -qq wezterm

echo "::endgroup::"
