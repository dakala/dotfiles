# set 256 color profile where possible
if [[ $COLORTERM == gnome-* && $TERM == xterm ]] && infocmp gnome-256color >/dev/null 2>&1; then
  export TERM=gnome-256color
elif infocmp xterm-256color >/dev/null 2>&1; then
  export TERM=xterm-256color
fi

# Make vim the default editor
export EDITOR="vim"

# Ignore duplicate commands in the history
export HISTCONTROL=ignoredups

# Increase the maximum number of lines contained in the history file
# (default is 500)
export HISTFILESIZE=10000

# Increase the maximum number of commands to remember
# (default is 500)
export HISTSIZE=10000

# Don't clear the screen after quitting a manual page
export MANPAGER="less -X"

# Make new shells get the history lines from all previous
# shells instead of the default "last window closed" history
export PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

# set prompt colors
export CLICOLOR=1
export GREP_OPTIONS="--color=auto"
export LSCOLORS=gxfxcxdxbxegedabagacad # Dark lscolor scheme

# Link Homebrew casks in `/Applications` rather than `~/Applications`
export HOMEBREW_CASK_OPTS="--appdir=/Applications"

# For compilers and pkg-config to find keg-only libpq (postgres) and ruby
export LDFLAGS="-L$HOMEBREW_PREFIX/opt/libpq/lib -L$HOMEBREW_PREFIX/opt/ruby/lib"
export CPPFLAGS="-I$HOMEBREW_PREFIX/opt/libpq/include -I$HOMEBREW_PREFIX/opt/ruby/include"
export PKG_CONFIG_PATH="$HOMEBREW_PREFIX/opt/libpq/lib/pkgconfig:$HOMEBREW_PREFIX/opt/ruby/lib/pkgconfig"

# Disable automatic brew cleanup. Unexpected cleanups when trying to install something
export HOMEBREW_NO_INSTALL_CLEANUP=1

# Turn off homebrew analytics
export HOMEBREW_NO_ANALYTICS=1

# Kept for scripts that still use BREW_PREFIX; always /opt/homebrew on Apple Silicon
export BREW_PREFIX="$HOMEBREW_PREFIX"

# Set the config path for the cheat cli
# https://github.com/cheat/cheat/blob/d34177729d3369da9d74756f8cf3a762bd96604c/INSTALLING.md#confyml
export CHEAT_CONFIG_PATH="~/.dotfiles/cheat/conf.yml"

# Docker runs native arm64 images by default. For a one-off amd64 image use
# `docker run --platform linux/amd64 ...` rather than forcing emulation globally.

# android
export ANDROID_HOME="$HOME/Library/Android/sdk"

# https://superuser.com/questions/365847/where-should-the-xdg-config-home-variable-be-defined
export XDG_CONFIG_HOME="$DOTFILES/.config"

# Starship prompt config (tracked in this repo)
export STARSHIP_CONFIG="$DOTFILES/.config/starship.toml"

# https://github.com/rtk-ai/rtk#privacy--telemetry
export RTK_TELEMETRY_DISABLED=1

# https://github.com/fern-api/fern/pull/4239
export FERN_DISABLE_TELEMETRY=true
