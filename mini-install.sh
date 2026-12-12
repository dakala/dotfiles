#!/usr/bin/env zsh
# Install only the Homebrew formulae and apps from lib/brew.

DOTFILES="${HOME}/.dotfiles"

cd ${DOTFILES}

source ./lib/utils
source ./lib/brew
source ./lib/report

require_apple_silicon
eval "$(/opt/homebrew/bin/brew shellenv)"
BREW_PREFIX="$HOMEBREW_PREFIX"

# Install Homebrew formulae
run_brew

# Install applications through Homebrew Cask
run_brew_cask

print_report
