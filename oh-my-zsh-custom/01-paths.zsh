# Directories to be prepended to PATH
declare -a dirs_to_prepend=(
  # Homebrew (Apple Silicon). Normally already on PATH via `brew shellenv` in .zshrc
  "$HOMEBREW_PREFIX/bin"
  "$HOMEBREW_PREFIX/sbin"

  # postgres libpq (keg-only)
  "$HOMEBREW_PREFIX/opt/libpq/bin"

  # Home bin
  "$HOME/.local/bin"

  # Ruby
  "$HOMEBREW_PREFIX/opt/ruby/bin"

  # ios
  "$HOME/.fastlane/bin"

  # Last so it ends up first: personal bin scripts win
  "$HOME/.dotfiles/bin"
)

# Prepend directories to PATH
for index in "${dirs_to_prepend[@]}"
do
  if [ -d $index ]; then
    # If these directories exist, then prepend them to existing PATH
    PATH="${index}:$PATH"
  fi
done

# Directories to be appended to PATH
declare -a dirs_to_append=(
  "/usr/bin"
  "$HOME/bin"
  "$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin" # Add brew-installed GNU core utilities bin
  "$HOME/.composer/vendor/bin"
  "$HOME/.orbstack/bin" # OrbStack docker CLI
  "/Applications/Docker.app/Contents/Resources/bin"

  # android
  "$HOME/Library/Android/sdk/emulator"
  "$HOME/Library/Android/sdk/platform-tools"
)

# Append directories to PATH
for index in "${dirs_to_append[@]}"
do
  if [ -d $index ]; then
    # If these bins exist, then append them to existing PATH
    PATH="$PATH:${index}"
  fi
done

fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")

unset dirs_to_prepend dirs_to_append

export PATH
fpath=($ZSH_CUSTOM/completions $fpath)
