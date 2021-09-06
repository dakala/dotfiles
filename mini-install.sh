#!/usr/bin/env zsh


DOTFILES="${HOME}/dotfiles"
BREW_PREFIX=$(brew --prefix)

cd ${DOTFILES}

# source ./lib/help
source ./lib/utils
source ./lib/brew

# Install Homebrew formulae
run_brew
 
# Install applications through Homebrew Cask
run_brew_cask
    
printf "Installed all brew packages...\n"

