# Mac setup

Apple Silicon. Rex needs macOS 15 or later. Nothing here has been run on a Mac
yet, so expect to fix a thing or two on the first pass.

## Install

1. Install [Homebrew](https://brew.sh) (it brings the Xcode command line tools).
2. Sign in to the App Store, so that Xcode can be installed.
3. Clone and run:

   ```sh
   git clone https://github.com/daniel-brandenburg/.dotfiles.git ~/.dotfiles
   ~/.dotfiles/mac/setup.sh
   ```

4. Make fish the login shell (Rex starts the login shell):

   ```sh
   echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
   chsh -s /opt/homebrew/bin/fish
   ```

## Installed by hand

**.NET**, in `~/.dotnet` as on Linux:

```sh
curl -sSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel 10.0
~/.dotnet/dotnet tool install -g EasyDotnet
~/.dotnet/dotnet tool install -g dotnet-ef
```

**Rust:**

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

**Rex:** [download it](https://www.superlogical.com/rex/download). In Settings >
Terminal > Keyboard, set the Option key so that left Option sends Alt.

## First run

- **Xcode:** open it once and accept the license, then
  `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`.
- **Android:** open Android Studio once and let the setup wizard install the SDK
  (adb, emulator, build tools) in `~/Library/Android/sdk`. Add the command-line
  tools in its SDK Manager too: until then `sdkmanager` is Homebrew's, which
  installs into its own folder unless you pass `--sdk_root=$ANDROID_HOME`.
- **Kotlin / Compose:** install the "Kotlin Multiplatform" plugin in IntelliJ
  IDEA or Android Studio, then run `kdoctor`. Add the IdeaVim plugin to pick up
  `.ideavimrc`.
- **AeroSpace:** open it and grant Accessibility access. Its docs also suggest:

  ```sh
  defaults write com.apple.dock expose-group-apps -bool true && killall Dock
  # "Displays have separate Spaces" off; log out afterwards
  defaults write com.apple.spaces spans-displays -bool true && killall SystemUIServer
  ```

- **Debugger keys:** in System Settings > Keyboard > Keyboard Shortcuts >
  Function Keys, use F1, F2 etc. as standard function keys. F11 also needs
  "Show Desktop" unbound under Mission Control.

## Copy from the Linux machine

This repo is public, so move these directly (1Password or a drive):

- `~/.ssh`
- `~/.microsoft/usersecrets` (.NET user secrets)
- `~/.gitconfig`, then run `gh auth setup-git`
- `~/.claude/CLAUDE.md`, `rules/`, `settings.json`, `statusline.sh`

## Left out on purpose

- **Node.** Without it Neovim has no TypeScript, ESLint, Prettier or Razor HTML
  support. To get it back: `brew install node`.
- **Flutter, Docker Desktop, Obsidian, JetBrains Toolbox.** Docker command-line
  tools are commented out at the bottom of the `Brewfile`.
- **Starship.** Uncomment it in the `Brewfile` if you want the prompt.

## Keys

AeroSpace uses Option where Sway uses Super (`.config/aerospace/aerospace.toml`).

| Keys | Action |
| --- | --- |
| Option+Enter / Option+Shift+Enter | Ghostty window / open Rex |
| Option+H J K L (add Shift) | focus (move) window |
| Option+1…0 (add Shift) | go to (send window to) workspace |
| Option+Tab | previous workspace |
| Option+B / E / S / W | split / toggle layout / stacked / tabbed |
| Option+F / Option+Shift+Space | fullscreen / float |
| Option+R | resize mode |
| Option+Shift+Q / C | close window / reload config |

Option+J/K no longer reaches Neovim or VS Code: use `<leader>j` and `<leader>k`
to move lines. Other Option+letter shortcuts in fish that AeroSpace binds (such
as Option+E) are taken too.

Ghostty and Rex use `Ctrl+A` as the leader, like WezTerm. Neither has every
WezTerm feature: Ghostty has no copy mode, tab list or workspaces, and neither
rotates panes. Ghostty tabs can misbehave under AeroSpace; splits are safer.
