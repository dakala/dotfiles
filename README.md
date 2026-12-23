# Dotfiles

> My macOS dotfiles for Zsh, for **Apple Silicon Macs only** (M1 and later).

Forked from [codfish/dotfiles](https://github.com/codfish/dotfiles) and kept in sync with it.

Homebrew is assumed to live in `/opt/homebrew`. The installer, `dotfiles` and `macosdefaults` stop with an error on Intel Macs, or in a Terminal running under Rosetta.

## Features

**Note:** Installation of `Oh My Zsh` is not optional. Everything else listed
below can be opted-out of.

- Installs Oh My Zsh with custom [exports](oh-my-zsh-custom/02-exports.zsh), [aliases](oh-my-zsh-custom/03-aliases.zsh), and [paths](oh-my-zsh-custom/01-paths.zsh).
- Loads a [selection of omz plugins](dotfiles/zshrc), [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) and [custom functions](functions).
- Uses the [Starship](https://starship.rs/) prompt ([config](.config/starship.toml)) with FiraCode Nerd Font, set as the font of the default profile in iTerm2 and Terminal.
- Installs AWS tools: the AWS CLI with the Session Manager plugin, CDK, SAM CLI, aws-vault and Granted (`assume <profile>`), plus the Oh My Zsh `aws` plugin.
- Installs mobile app tools: Java 17, CocoaPods, pnpm and the Expo CLI (`eas`), plus Android Studio and the Android SDK tools with the applications. See [Mobile apps](#mobile-apps).
- Installs custom "dotfiles":
  - [`.curlrc`](dotfiles/curlrc)
  - [`.gemrc`](dotfiles/gemrc)
  - [`.gitattributes`](dotfiles/gitattributes)
  - [`.gitconfig`](dotfiles/gitconfig)
  - [`.gitignore`](dotfiles/gitignore)
  - [`.ripgreprc`](dotfiles/ripgreprc)
  - [`.zshrc`](dotfiles/zshrc)
- Manages [Claude Code](#claude-code) config from [`claude/`](claude), plus a [`claude`](bin/claude) wrapper used by both the terminal and VS Code.
- Installs Homebrew, [fnm](https://github.com/Schniz/fnm) and the latest LTS Node.js, PHP and Composer.
- Installs a selection of [brew formulae](lib/brew).
- Runs `brew update`, `brew upgrade` and `brew cleanup`.
- Optionally applies custom [macOS defaults](bin/macosdefaults) with `--configure-macos`.
- Optionally installs [applications](lib/brew) via `brew install --cask` with `--install-casks` (on by default in `install.sh`).
- Ends with a report of what was installed, what failed and what was skipped, also saved to `~/Library/Logs/dotfiles-report.txt`.

## Prerequisites

The installer fetches everything else itself: the Xcode Command Line Tools, Homebrew and git. Don't install Xcode, git or Homebrew first. A new Mac needs only these steps, from unboxing to the install command:

1. **Go through Setup Assistant.**
   - Create your user account here. The first account is an administrator, which the installer needs for `sudo`. It asks for this account's password once.
   - Signing in with your Apple Account and turning on iCloud is fine. The installer doesn't use either, and doesn't need the App Store.
   - Turn on FileVault when asked. If it's off, `macosdefaults` warns you at the end.
2. **Update macOS** (System Settings → General → Software Update) and restart if asked, so that an update doesn't restart the Mac partway through the run.
3. **Plug in the power adapter and connect to a fast network.** The run downloads several gigabytes (the Command Line Tools, Android Studio and the other apps) and takes a while. Keep the lid open so the Mac doesn't sleep.
4. **Open Safari once, then quit it.** This creates Safari's settings folder, which `macosdefaults` changes.
5. **Give Terminal Full Disk Access** (optional), so that the Safari settings apply on the first run: System Settings → Privacy & Security → Full Disk Access, click **+** and choose Applications → Utilities → Terminal. If Terminal is open, quit and reopen it. If you skip this step, the end-of-run report lists it under **To do**.
   - On macOS 27 (Golden Gate), a popup then suggests choosing folders for Terminal instead. Click **Bypass System Protections**: that's the button that gives Full Disk Access (confirmed on 27.3).
   - To check, run `ls ~/Library/Containers/com.apple.Safari/Data/Library/Preferences` in the reopened Terminal. It should list files.
   - This lets anything you run in Terminal read protected data such as Mail, Messages and backups. Only the Safari settings need it, so you can turn it off again after the run.
6. **Open Terminal** (Applications → Utilities, or ⌘Space and type "Terminal"). Use the built-in Terminal: iTerm2 isn't installed yet. It must run natively, not under Rosetta, which is the default on a new Mac.

Have these ready:

- your git name and email, which the run asks for (or pass them as variables, see below)
- your GitHub, GitLab and Bitbucket logins and their two-factor devices, for the end of the run
- a passphrase for your new SSH key (macOS remembers it in the Keychain)
- your Claude account, for `claude` after the run

Only if you use them: your AWS SSO start URL and region, and your Alfred Powerpack licence. Alfred works without the Powerpack, and the AWS tools are installed whether or not you set up profiles.

## Installation

On a new Mac, run this one command. It needs your password once, runs unattended, then needs you again at the end:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/dakala/dotfiles/main/install.sh)"
```

The command:

- installs the Xcode Command Line Tools and Homebrew
- installs the formulae and apps
- applies the [macOS defaults](bin/macosdefaults)
- links the dotfiles and configures git, VS Code, iTerm2 and Terminal
- creates your SSH key and adds it to GitHub, GitLab and Bitbucket.

It answers "yes" to its own confirmation prompts. At the end it asks for your git name and email, then takes you through the [SSH key and Git logins](#ssh-key-github-gitlab-and-bitbucket).

To skip the git name and email prompts, name the Mac, or add packages on top of the standard lists (see [Extra packages](#extra-packages)), set variables first:

```sh
GIT_AUTHOR_NAME="Your Name" GIT_AUTHOR_EMAIL="you@example.com" \
COMPUTER_NAME=mymac EXTRA_BREW_CASKS="spotify zoom" \
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/dakala/dotfiles/main/install.sh)"
```

Use `bash -c "$(curl ...)"` rather than `curl ... | bash`: with a pipe, the script can't read from your keyboard.

The installer may overwrite existing dotfiles in `$HOME`.

### What's automated, and what's left

Set up for you:

- **Git identity**: saved to `~/.gitconfig.local`, which `~/.gitconfig` includes. It comes from `GIT_AUTHOR_NAME`/`GIT_AUTHOR_EMAIL`, or you're asked once.
- **VS Code**: `claudeCode.claudeProcessWrapper` points at [`bin/claude`](bin/claude). The terminal font is set to FiraCode Nerd Font Mono and `window.zoomLevel` to 1 (one step bigger), unless you've already chosen them: VS Code's zoom shortcuts change only the current window, so new windows open at this level. A `claudeCode.initialPermissionMode` of `acceptEdits` is removed so Claude starts in auto mode. The previous file is kept as `settings.json.bak`.
- **iTerm2**: FiraCode Nerd Font Mono 16pt in your default profile, if it still uses a stock font (Monaco or Menlo). In light mode, the Tango Light colours with bold text in normal colours, not bright ones, because the stock ones are made for dark backgrounds and the prompt's path is hard to read on white; dark mode keeps its colours. That's skipped if you've already given light mode colours of its own. iTerm2 must be closed for these; if it's open, the report says so under **To do**.
- **Terminal**: FiraCode Nerd Font Mono 14pt in your default profile, if it still uses Apple's stock font (SF Mono or Menlo). Run from iTerm2, macOS asks once to let iTerm2 control Terminal.
- **Touch ID for `sudo`**: use your fingerprint instead of your password in the terminal. If iTerm2 still asks for the password, turn off **Settings → Advanced → Allow sessions to survive logging out and back in** and restart it.
- **DDEV**: `mkcert`'s local certificate authority is trusted, so browsers accept DDEV's HTTPS sites. For Firefox, open it once and run `dotfiles` again. If your router blocks `*.ddev.site` addresses, they're looked up at Cloudflare's DNS (1.1.1.1) instead, so DDEV doesn't need your password for each new site.
- **OrbStack**: its `docker` command and plugins, which DDEV needs, are linked into place. On Macs with 32 GB of memory or more, the default 8 GB memory limit is raised to 16 GB. A limit you've set yourself is kept.
- **Alfred**: ⌘Space is freed from Spotlight.
- **Full Disk Access**: the right System Settings pane is opened for you, so it's one toggle.

Some steps need you: logins, licences, and permissions that macOS won't let a script grant. The report at the end of every run lists, under **To do**, only those that are still outstanding on this Mac:

| Step | Command |
| :- | :- |
| Full Disk Access for your terminal, so the Safari settings apply | toggle it in the pane that opens, then run `macosdefaults` |
| SSH key, GitHub, GitLab or Bitbucket, if you skipped one | `dotfiles --no-sync --no-packages` |
| Claude Code login | `claude` |
| AWS profiles | `aws configure sso`, or `granted sso populate --sso-region <region> <start-url>` for every account at once |
| Alfred Powerpack | open Alfred and enter your licence |

### SSH key, GitHub, GitLab and Bitbucket

The last part of the run needs you for a few minutes. It waits for you before each step, and you can skip any of the hosts:

1. **SSH key**: choose a passphrase. This creates `~/.ssh/id_ed25519`, one key for all three accounts, and saves the passphrase in the Keychain. An existing key at that path is kept.
2. **GitHub**: approve the login in your browser. The one-time code is already on the clipboard. `gh` is then logged in and your key is uploaded.
3. **GitLab** (gitlab.com): approve the login in your browser. `glab` is then logged in and your key is uploaded.
4. **Bitbucket**: the SSH keys page opens with your key on the clipboard. Choose **Add key** and paste it. Bitbucket has no CLI login, so this one can't be fully automated. Its SSH host is now `ssh.bitbucket.org`; `~/.ssh/config` sends the old `bitbucket.org` there, so existing clones keep working.

Each upload is checked by connecting to the host with the key. Later runs of `dotfiles` ask only about hosts that aren't set up yet. The key is named after the Mac, so set `COMPUTER_NAME` if you want a particular name.

## Usage

Run the dotfiles command:

```sh
dotfiles
```

You should run the update when:

- You make a change to `~/.dotfiles/dotfiles/gitconfig` (the only file that is
  copied rather than symlinked).
- You want to pull changes from the remote repository.
- You want to update Homebrew formulae.

Options:

| Option | Effect |
| :- | :- |
| `-h`, `--help` | Help |
| `--no-packages` | Skip package (brew/node/etc) updates |
| `--no-sync` | Skip pulling from the remote repository |
| `--configure-macos` | Apply the macOS settings in [`bin/macosdefaults`](bin/macosdefaults) |
| `--install-casks` | Install mac apps via brew cask (skips any that are already present) |
| `-y`, `--yes` | Answer "yes" to all confirmation prompts |

Each run ends with a report listing what was installed or updated, what failed and what was skipped. It's also saved to `~/Library/Logs/dotfiles-report.txt`. If anything failed, fix it and run `dotfiles --no-sync` again: anything already installed is skipped.

### Extra packages

To install more formulae or apps on one machine without editing [`lib/brew`](lib/brew), list them (space- or comma-separated) in these variables. They're added to the standard lists, never replace them:

| Variable | Adds |
| :- | :- |
| `EXTRA_BREW_FORMULAE` | Homebrew formulae, e.g. `"k9s terraform"` |
| `EXTRA_BREW_CASKS` | Homebrew casks, installed with `--install-casks`, e.g. `"spotify zoom"` |

Pass them for one run (`EXTRA_BREW_CASKS="spotify" dotfiles`) or export them in `~/.zshrc.before` to keep them for every run.

Database and web servers (MariaDB, MongoDB, Apache) are deliberately not on the standard list: they run in containers, through DDEV. To connect from the Mac, use TablePlus or Studio 3T, or `ddev mysql` inside a project. If you need a command-line client for a remote database, add it here, e.g. `EXTRA_BREW_FORMULAE="mongosh mariadb"`.

Global npm packages are not installed by default. To opt in, uncomment `install_npm_packages` in [`bin/dotfiles`](bin/dotfiles) and edit the list in [`lib/node`](lib/node).

### Mobile apps

These steps need your password, a licence or a login, so do them once by hand:

```sh
# iPhone: install Xcode from the App Store first
sudo xcode-select -s /Applications/Xcode.app
sudo xcodebuild -license
sudo xcodebuild -runFirstLaunch
xcodebuild -downloadPlatform iOS   # simulator, about 9 GB

# Android: SDK and emulator image (asks you to accept Google's licences)
sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "emulator" \
  "cmdline-tools;latest" "platforms;android-36" "build-tools;36.0.0" \
  "system-images;android-36;google_apis;arm64-v8a"
"$ANDROID_HOME/cmdline-tools/latest/bin/avdmanager" create avd -n pixel_api36 -d pixel_7 \
  -k "system-images;android-36;google_apis;arm64-v8a"

# Expo
eas login
```

Then, in a new terminal window, `emulator -avd pixel_api36` starts the Android emulator.

## Custom macOS defaults

Apply them during `dotfiles` with `--configure-macos` (you'll be asked first), or on their own:

```sh
macosdefaults
```

Run it as your normal user: it calls `sudo` itself where needed. The computer name is left alone unless you set one: `COMPUTER_NAME=name macosdefaults`.

## Staying in sync with upstream

```sh
git fetch upstream
git merge upstream/main
```

## Claude Code

Shared Claude Code config lives in [`claude/`](claude) and is layered with untracked, per-machine files:

| File | Tracked | How it's used |
| :- | :- | :- |
| [`claude/settings.json`](claude/settings.json) | Yes | Base user settings (notification hooks, auto mode: Claude goes ahead without asking and stops only for risky or destructive actions) |
| `~/.claude/settings.local.json` | No | Machine-specific overrides |
| `~/.claude/settings.json` | No | **Generated** from the two above on every `claude` launch. Don't edit it directly |
| [`claude/CLAUDE.md`](claude/CLAUDE.md) | Yes | Global instructions, symlinked to `~/.claude/CLAUDE.md` |
| `~/.claude/CLAUDE.local.md` | No | Optional per-machine instructions, imported at the end of `CLAUDE.md` |
| [`claude/bin/`](claude/bin) | Yes | Hook scripts, each symlinked into `~/.claude/bin/` |

[`bin/claude`](bin/claude) runs [`bin/claude-settings`](bin/claude-settings) to regenerate `~/.claude/settings.json`, then starts the real CLI. Objects merge recursively, arrays are combined, and local values win. Changes Claude writes to `~/.claude/settings.json` (e.g. via `/permissions`) are backed up to `~/.claude/backups/` and overwritten, so move anything you want to keep into the base or local file. `model`, `effortLevel`, `enabledPlugins` and `extraKnownMarketplaces` are kept as Claude writes them.

## Local/private

Any private and custom shell commands and configuration should be placed in a
`~/.zshrc.before` or `~/.zshrc.after` file. These files are not under version
control. If either exists, it's sourced by `.zshrc`.

- `~/.zshrc.before`: sourced **before** `oh-my-zsh.sh` is loaded, e.g. for `ZSH_THEME` or plugin configuration.
- `~/.zshrc.after`: sourced **after** `oh-my-zsh.sh` is loaded, to override anything it set.

Example `~/.zshrc.before` (your git name and email go in `~/.gitconfig.local`, not here):

```sh
# Extra packages for this machine (see Extra packages)
export EXTRA_BREW_FORMULAE="k9s"
export EXTRA_BREW_CASKS="spotify zoom"
```

## Acknowledgements

- [@codfish](https://github.com/codfish) (Chris O'Donnell), [codfish/dotfiles](https://github.com/codfish/dotfiles)
- [@necolas](https://github.com/necolas) (Nicolas Gallagher), [necolas/dotfiles](https://github.com/necolas/dotfiles)
- [@mathiasbynens](https://github.com/mathiasbynens) (Mathias Bynens), [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)
