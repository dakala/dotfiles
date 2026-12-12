#!/bin/bash

set -e

# Settings
DOTFILES="${HOME}/.dotfiles"
ZSH="$DOTFILES/oh-my-zsh"
ZSH_CUSTOM="${DOTFILES}/oh-my-zsh-custom"
HOMEBREW_PREFIX="/opt/homebrew"

# Overridable settings
DOTFILES_REPO=${DOTFILES_REPO:-dakala/dotfiles}
DOTFILES_TARBALL_PATH="https://github.com/${DOTFILES_REPO}/tarball/main"

# Apple Silicon only. A Terminal running under Rosetta also reports x86_64.
if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  printf "These dotfiles require macOS on Apple Silicon (arm64). Detected: %s %s.\n" "$(uname -s)" "$(uname -m)"
  if [[ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" == "1" ]]; then
    printf "This shell is running under Rosetta. Open a native (arm64) Terminal and try again.\n"
  fi
  exit 1
fi

# If missing, download and extract the dotfiles repository
if [[ ! -d ${DOTFILES} ]]; then
  printf "$(tput setaf 7)Downloading dotfiles...\033[m\n"
  mkdir ${DOTFILES}
  # Get the tarball
  curl -fsSLo ${HOME}/dotfiles.tar.gz ${DOTFILES_TARBALL_PATH}
  # Extract to the dotfiles directory
  tar -zxf ${HOME}/dotfiles.tar.gz --strip-components 1 -C ${DOTFILES}
  # Remove the tarball
  rm -rf ${HOME}/dotfiles.tar.gz
fi

cd ${DOTFILES}
source ./lib/utils

# Validate sudo credentials upfront
e_header "This script may require sudo privileges for some operations..."
sudo -v

# Keep sudo alive until the script ends: the Xcode Command Line Tools and some
# casks take longer than sudo's 5-minute timeout.
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Check for Homebrew. Its installer also installs the Xcode Command Line Tools
# if they're missing, so there's no separate step for them.
if [[ ! -x "${HOMEBREW_PREFIX}/bin/brew" ]]; then
  e_header "Installing Homebrew (and the Xcode Command Line Tools if needed)..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make `brew` available in this session and in login shells
eval "$(${HOMEBREW_PREFIX}/bin/brew shellenv)"
if ! grep -qs "brew shellenv" "${HOME}/.zprofile"; then
  echo "eval \"\$(${HOMEBREW_PREFIX}/bin/brew shellenv)\"" >> "${HOME}/.zprofile"
fi

# Check for git
if ! brew list git &> /dev/null; then
  e_header "Updating Homebrew..."
  brew update
  e_header "Installing Git..."
  brew install git
fi

# Initialize the git repository if it's missing
if ! is_git_repo; then
  e_header "Initializing git repository..."
  git init
  git remote add origin https://github.com/${DOTFILES_REPO}
  git checkout -b main
  git fetch origin main
  # Reset the index and working tree to the fetched HEAD
  git reset --hard FETCH_HEAD
fi

# store DOTFILES_REPO env var in custom zsh script for syncing later if not already present
if ! grep -q "^export DOTFILES_REPO=" "$ZSH_CUSTOM/00-dotfiles.zsh" 2>/dev/null; then
  echo "export DOTFILES_REPO=${DOTFILES_REPO}" > $ZSH_CUSTOM/00-dotfiles.zsh
fi

# If missing, download and extract the ohmyzsh repository
if [[ ! -d ${ZSH} ]]; then
  ZSH="$ZSH" RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Run the dotfiles for the first time. On a new machine everything is wanted,
# so install apps, apply macOS defaults and skip the confirmation prompts.
# Any flags you pass are added (e.g. --no-sync).
zsh bin/dotfiles --install-casks --configure-macos --yes "$@"

zsh -l
