# Disable fish greeting
set -g fish_greeting

# Colors
set -U fish_color_param d4d4d4
set -U fish_color_command d4d4d4
set -U fish_color_valid_path d4d4d4

# Run fastfetch on new interactive shells             You may comment/uncomment these 3 lines if you don't want to see fastfetch everytime you open the terminal
#if status is-interactive
#    fastfetch
#end

function starship_transient_prompt_func
    starship module character
end
function starship_transient_rprompt_func
    starship module custom.transient_time
end
starship init fish | source

# eza aliases
alias l="eza --icons"
alias ll="eza -la --icons --git"
alias lll="eza -lah --icons --git"
alias lt="eza --tree --icons"

alias reload="source ~/.config/fish/config.fish"
alias matrix='unimatrix -s 95'
alias ll='ls -a'
alias yt='ytfzf'
alias ytm='ytfzf -m'
alias v='nvim'
alias ff='fastfetch'
alias os='cat /etc/os-release'
alias sessiontype='echo $XDG_SESSION_TYPE'
alias vel='nvim ~/veluna/src-tauri/packaging/postinst.sh'
alias agy='~/Antigravity-x64/antigravity'
alias dev='npm run tauri dev'
alias build='npm run tauri build'
alias cdv='cd ~/veluna/'
alias cdf='cd ~/fedora-configs/'
alias cdx='cd ~/dexrice/'
alias dex='nvim ~/dexrice/install.sh'
alias learn='xdg-open 'https://www.youtube.com/playlist?list=PLG49S3nxzAnl_tQe3kvnmeMid0mjF8Le8''
alias cdp='cd ~/python-notes/'
alias dotv='cd ~/.config/nvim/'
alias vt='nvim ~/.config/tmux/tmux.conf'
alias dott='cd ~/.config/tmux/'
alias vk='nvim ~/.config/kitty/kitty.conf'
alias dotk='cd ~/.config/kitty/'

fish_add_path /home/dex/.local/bin

function push
    if not git rev-parse --is-inside-work-tree >/dev/null 2>&1
        echo "Not inside a git repository." >&2
        return 1
    end

    if test -z (git status --porcelain | string collect)
        echo "Nothing to commit"
        return 0
    end

    set -l msg
    if test (count $argv) -gt 0
        set msg (string join " " -- $argv)
    else
        read -P "Commit message: " msg; or return 1
    end

    if test -z (string trim -- $msg)
        echo "Aborted: commit message cannot be empty." >&2
        return 1
    end

    set -l add_out (git add -A 2>&1 | string collect)
    if test $pipestatus[1] -ne 0
        printf '%s\n' $add_out >&2
        return 1
    end

    if git diff --cached --quiet
        echo "Nothing to commit"
        return 0
    end

    set -l commit_out (git commit -m "$msg" 2>&1 | string collect)
    if test $pipestatus[1] -ne 0
        printf '%s\n' $commit_out >&2
        return 1
    end

    set -l push_out (git push 2>&1 | string collect)
    set -l rc $pipestatus[1]
    if test $rc -eq 0
        printf '%sSuccessfully pushed to GitHub%s\n' (set_color --bold green) (set_color normal)
    else
        printf '%s\n' $push_out >&2
        return $rc
    end
end
