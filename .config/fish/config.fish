# Homebrew (macOS). Has to come first: everything below looks tools up on PATH.
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

function fish_greeting
    fastfetch
end

# Aliases
# alias node="bun"
# alias npm="bun"
alias cat="bat"
alias ls="eza --group-directories-last --all --long --header --no-user --git --icons auto"
alias ld="eza --only-dirs --long --header --no-user --total-size --git-repos --icons auto"
alias ff="fd"
alias ffd="fd -t d"
alias gff="git fuzzy pick"

alias ppp='echo $PATH | tr " " "\n"'
if test (uname) = Darwin
    alias sdn='sudo shutdown -h now'
    alias rsn='sudo shutdown -r now'
    alias e='open'
else
    alias sdn='systemctl poweroff'
    alias rsn='systemctl reboot'
    alias e='xdg-open'
end

alias gui='lazygit'
alias dui='lazydocker'
alias sui='lazysql'

# Load custom functions (if you have any)
if test -d $HOME/.config/fish/functions
    for file in $HOME/.config/fish/functions/*.fish
        source $file
    end
end


set -Ux EDITOR nvim
set -Ux VISUAL nvim
set -Ux PAGER less

# set -Ux GOPATH $HOME/.go
# set -Ux GOBIN $HOME/.go/bin
set -Ux DOTNET_ROOT $HOME/.dotnet
set -Ux BUN_INSTALL $HOME/.bun

if test (uname) = Darwin
    # GOROOT stays unset: Homebrew's go finds its own.
    if test -x /usr/libexec/java_home; and /usr/libexec/java_home >/dev/null 2>&1
        set -gx JAVA_HOME (/usr/libexec/java_home)
    end
    set -gx ANDROID_HOME $HOME/Library/Android/sdk
else
    set -Ux TERMINAL wezterm
    set -Ux GOROOT /usr/local/go
    set -Ux JAVA_HOME /usr/lib/jvm/java-25-openjdk/
    set -Ux CHROME_EXECUTABLE google-chrome-stable
    set -gx ANDROID_HOME $HOME/.android
end
set -gx ANDROID_SDK_ROOT $ANDROID_HOME

# Path exports
set -e fish_user_paths
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.pub-cache/bin
fish_add_path $HOME/go/bin
fish_add_path $DOTNET_ROOT
fish_add_path $DOTNET_ROOT/tools
fish_add_path $JAVA_HOME/bin
# fish_add_path $ANDROID_HOME
fish_add_path $GOROOT/bin
fish_add_path /opt/nvim-linux64/bin
fish_add_path $HOME/.zig/zig
fish_add_path $HOME/.tools/bin
fish_add_path $BUN_INSTALL/bin
fish_add_path $HOME/.flutter/bin

# Added by get-aspire-cli.sh
fish_add_path $HOME/.aspire/bin


fish_add_path $HOME/.pulumi/bin

# adb, emulator and sdkmanager from the Android SDK
if test (uname) = Darwin
    fish_add_path $ANDROID_HOME/platform-tools $ANDROID_HOME/emulator $ANDROID_HOME/cmdline-tools/latest/bin
end

# Source zoxide (autojump replacement)
zoxide init fish --cmd cd | source

# Optional prompt: only if installed
if command -q starship
    starship init fish | source
end

# fzf key bindings (equivalent to `source (fzf --fish)`)
fzf --fish | source
