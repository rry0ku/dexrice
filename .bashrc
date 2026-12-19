# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
  debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color | xterm-kitty) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
  if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
    # We have color support; assume it's compliant with Ecma-48
    # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
    # a case would tend to support setf rather than setaf.)
    color_prompt=yes
  else
    color_prompt=
  fi
fi

if [ "$color_prompt" = yes ]; then
  PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
  PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
  PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
  ;;
*)
  ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias ls='ls --color=auto'
  #alias dir='dir --color=auto'
  #alias vdir='vdir --color=auto'

  #alias grep='grep --color=auto'
  #alias fgrep='fgrep --color=auto'
  #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
#alias ll='ls -l'
#alias la='ls -A'
#alias l='ls -CF'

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
alias venv="source .venv/bin/activate.fish"
alias cvenv="python3 -m venv .venv"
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

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
  . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
. "$HOME/.cargo/env"

push() {
  local status_out unmerged conflict_out add_out diff_out commit_out push_out ahead rc msg need_commit=1

  status_out=$(git status --porcelain 2>&1)
  rc=$?
  if [ "$rc" -ne 0 ]; then
    printf '%s\n' "$status_out" >&2
    return "$rc"
  fi

  if [ -z "$status_out" ]; then
    need_commit=0
    if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
      ahead=$(git rev-list --count '@{u}..HEAD' 2>/dev/null)
      if [ -z "$ahead" ] || [ "$ahead" = "0" ]; then
        printf '\033[1;33mNothing to commit\033[0m\n'
        return 0
      fi
    elif ! git rev-parse --verify HEAD >/dev/null 2>&1; then
      printf '\033[1;33mNothing to commit\033[0m\n'
      return 0
    fi
  fi

  if [ "$need_commit" -eq 1 ]; then
    unmerged=$(git ls-files -u 2>/dev/null)
    if [ -n "$unmerged" ]; then
      conflict_out=$(git commit 2>&1)
      rc=$?
      printf '\033[1;33m%s\033[0m\n' "$conflict_out" >&2
      return "$rc"
    fi

    if [ $# -gt 0 ]; then
      msg="$*"
    else
      IFS= read -r -p "Commit message: " msg || return 1
    fi

    add_out=$(git add -A 2>&1)
    rc=$?
    if [ "$rc" -ne 0 ]; then
      printf '%s\n' "$add_out" >&2
      return "$rc"
    fi

    diff_out=$(git diff --cached --quiet 2>&1)
    rc=$?
    if [ "$rc" -eq 0 ]; then
      if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
        ahead=$(git rev-list --count '@{u}..HEAD' 2>/dev/null)
        if [ -z "$ahead" ] || [ "$ahead" = "0" ]; then
          printf '\033[1;33mNothing to commit\033[0m\n'
          return 0
        fi
      else
        printf '\033[1;33mNothing to commit\033[0m\n'
        return 0
      fi
    elif [ "$rc" -ne 1 ]; then
      printf '%s\n' "$diff_out" >&2
      return "$rc"
    else
      commit_out=$(git commit -m "$msg" 2>&1)
      rc=$?
      if [ "$rc" -ne 0 ]; then
        printf '%s\n' "$commit_out" >&2
        return "$rc"
      fi
    fi
  fi

  push_out=$(git push 2>&1)
  rc=$?
  if [ "$rc" -eq 0 ]; then
    printf '\033[1;32mSuccessfully pushed to GitHub\033[0m\n'
  else
    case "$push_out" in
    *"No configured push destination"* | *"has no upstream branch"*)
      printf '\033[1;33m%s\033[0m\n' "$push_out" >&2
      ;;
    *)
      printf '%s\n' "$push_out" >&2
      ;;
    esac
    return "$rc"
  fi
}

# Added by Antigravity CLI installer

# Wallpaper-synced cmatrix ("cyan" = ANSI color6, dynamically themed to your wallpaper primary color by DMS)
alias cmatrix='cmatrix -C cyan'
