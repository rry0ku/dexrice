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

fish_add_path ~/.cargo/bin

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
alias venv="source .venv/bin/activate.fish"
alias cvenv="python3 -m venv .venv"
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
    set -l status_out (git status --porcelain 2>&1 | string collect)
    set -l rc $pipestatus[1]
    if test $rc -ne 0
        printf '%s\n' "$status_out" >&2
        return $rc
    end

    set -l need_commit 1
    if test -z "$status_out"
        set need_commit 0
        if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1
            set -l ahead (git rev-list --count '@{u}..HEAD' 2>/dev/null)
            if test -z "$ahead" -o "$ahead" = 0
                printf '\033[1;33mNothing to commit\033[0m\n'
                return 0
            end
        else if not git rev-parse --verify HEAD >/dev/null 2>&1
            printf '\033[1;33mNothing to commit\033[0m\n'
            return 0
        end
    end

    if test $need_commit -eq 1
        set -l unmerged (git ls-files -u 2>/dev/null | string collect)
        if test -n "$unmerged"
            set -l conflict_out (git commit 2>&1 | string collect)
            set rc $pipestatus[1]
            printf '\033[1;33m%s\033[0m\n' "$conflict_out" >&2
            return $rc
        end

        set -l msg
        if test (count $argv) -gt 0
            set msg (string join " " -- $argv)
        else
            read -P "Commit message: " msg; or return 1
        end

        set -l add_out (git add -A 2>&1 | string collect)
        set rc $pipestatus[1]
        if test $rc -ne 0
            printf '%s\n' "$add_out" >&2
            return $rc
        end

        set -l diff_out (git diff --cached --quiet 2>&1 | string collect)
        set rc $pipestatus[1]
        if test $rc -eq 0
            if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1
                set -l ahead (git rev-list --count '@{u}..HEAD' 2>/dev/null)
                if test -z "$ahead" -o "$ahead" = 0
                    printf '\033[1;33mNothing to commit\033[0m\n'
                    return 0
                end
            else
                printf '\033[1;33mNothing to commit\033[0m\n'
                return 0
            end
        else if test $rc -ne 1
            printf '%s\n' "$diff_out" >&2
            return $rc
        else
            set -l commit_out (git commit -m "$msg" 2>&1 | string collect)
            set rc $pipestatus[1]
            if test $rc -ne 0
                printf '%s\n' "$commit_out" >&2
                return $rc
            end
        end
    end

    set -l push_out (git push 2>&1 | string collect)
    set rc $pipestatus[1]
    if test $rc -eq 0
        printf '\033[1;32mSuccessfully pushed to GitHub\033[0m\n'
    else if string match -q -- '*No configured push destination*' "$push_out"; or string match -q -- '*has no upstream branch*' "$push_out"
        printf '\033[1;33m%s\033[0m\n' "$push_out" >&2
        return $rc
    else
        printf '%s\n' "$push_out" >&2
        return $rc
    end
end

# Wallpaper-synced cmatrix ("cyan" = ANSI color6, dynamically themed to your wallpaper primary color by DMS)
alias cmatrix='cmatrix -C cyan'
