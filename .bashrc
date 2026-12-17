# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples
# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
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

# ANSI escape codes for colors. Should work on most systems.
# A bare `tput` call is unreliable in non-interactive / no-control-tty contexts:
#   - if TERM is unset, `tput` prints "No value for $TERM" to stderr
#   - an interactive `bash -i` with no tty sets TERM=dumb as a *shell variable*
#     it does not export, so `tput` (a child process) still sees no TERM and the
#     above error fires even though `[ -n "$TERM" ]` would be true.
# So probe `tput` once (stderr silenced) and only trust its output when it
# actually produced a color escape; otherwise fall back to the raw sequences.
tput_ok=0
if command -V tput &> /dev/null;then
    # A working tput prints the escape sequence on stdout; a broken one
    # (TERM unset/not inherited) prints nothing on stdout.
    _tput_probe="$(tput setaf 1 2>/dev/null)"
    if [ -n "$_tput_probe" ];then
        tput_ok=1
    fi
    unset _tput_probe
fi
if [ "$tput_ok" -eq 1 ];then
    red_color="$(tput setaf 1)"
    green_color="$(tput setaf 2)"
    yellow_color="$(tput setaf 3)"
    blue_color="$(tput setaf 6)"
    reset_color="$(tput sgr0)"
else
    red_color="\033[31m"
    green_color="\033[32m"
    yellow_color="\033[33m"
    blue_color="\033[36m"
    reset_color="\033[0m"
fi
unset tput_ok

# source git completion + PS1 utils, since they are not included per default
# see also https://www.macinstruct.com/tutorials/how-to-enable-git-tab-autocomplete-on-your-mac/ and
#   https://stackoverflow.com/questions/12870928/mac-bash-git-ps1-command-not-found
# bash files were downloaded from:
# - https://raw.githubusercontent.com/git/git/master/contrib/completion/git-completion.bash
# - https://raw.github.com/git/git/master/contrib/completion/git-prompt.sh
for f in git-completion.bash git-prompt.sh;do
    if [ -f $HOME/.local/lib/git-tools/$f ];then
        . $HOME/.local/lib/git-tools/$f
    fi
done

# Function to retrieve branch of current git project.
# If __git_ps1 is not present (which comes ordinary with git's completion utils), this remains silent.
export GIT_PS1_SHOWDIRTYSTATE=true         # indicate with "*" if there are untracked changes 
                                           # and with "+" if there are staged changes
export GIT_PS1_SHOWUNTRACKEDFILES=true     # indicate with "%" if there are untracked files
export GIT_PS1_SHOWUPSTREAM=true           # indicate with ">" if you are before or with "<" behind the upstream branch
git_infos () {
    __git_ps1 "[%s] " 2> /dev/null
}

PS1="${debian_chroot:+($debian_chroot)}""\[${yellow_color}\]"'$(git_infos)'"\[${reset_color}\]"
PS1="${PS1}\[${green_color}\]\u@\h\[${reset_color}\]:\[${blue_color}\]\w\[${reset_color}\]\$ "
# It is important to surround the colors within $PS1 with "\[" and "\]". 
# Otherwise it will also apply the correct coloring but cause problems handling longer statements.
# See also https://askubuntu.com/questions/111840/ps1-problem-messing-up-cli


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
alias ll='ls -lahs'
alias la='ls -A'
alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

alias cfg='$(which git) --git-dir=$HOME/.cfg/ --work-tree=$HOME'
alias cfgedit='GIT_DIR=$HOME/.cfg GIT_WORK_TREE=$HOME vim'


# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  elif [ -f /opt/homebrew/etc/profile.d/bash_completion.sh ]; then
    # Homebrew bash-completion (works with macOS' bash 3.2)
    . /opt/homebrew/etc/profile.d/bash_completion.sh
  fi
fi


# >>> Homebrew initialization >>>
if [ "$(uname -s)" == "Darwin" ];then
    if [ -f /opt/homebrew/bin/brew ];then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi
# <<< homebrew initialization

export PATH="$HOME/.local/bin:$PATH"

# >>> uv initialization >>>
# In case of MacOS, this needs to happen after the Homebrew initialzation,
#  as this one contains potential python environments.
if [ -z "${DISABLE_UV_INIT:-}" ] && command -v uv &> /dev/null ;then
    eval "$(uv generate-shell-completion bash)"
    BASE_UV_VENV_PATH=$HOME/.local/lib/uv_base
    BASE_UV_PYTHON_VERSION=3.12
    export UV_PYTHON_PREFERENCE=only-managed
    # pin python version only in $HOME to prevent `.python-version`-files appearing everywhere.
    ( cd $HOME && uv python pin $BASE_UV_PYTHON_VERSION > /dev/null )
    if [ ! -f $BASE_UV_VENV_PATH/bin/activate ];then
        uv venv --no-project $HOME/.local/lib/uv_base
    fi
    activate_base_venv() {
        source $BASE_UV_VENV_PATH/bin/activate
    }
fi
# <<< uv initialization

# Prevent usage of Keyring within Poetry
export PYTHON_KEYRING_BACKEND=keyring.backends.null.Keyring

# Enables automatic loading of screen-session specific bash utilities
CURRENT_SCREENSESSION=$(echo "$STY" | cut -d. -f2)
if [ -f $HOME/.local/screen_env/$CURRENT_SCREENSESSION ];then
    . $HOME/.local/screen_env/$CURRENT_SCREENSESSION
fi

# allow parallel maintaining of bash history (e.g. in different sceen sessions)
export PROMPT_COMMAND='history -a'


# >>> Cargo initialization
if [ -f $HOME/.cargo/env ];then 
    . "$HOME/.cargo/env"
fi
# <<< Cargo initialization


# >>> nvm initialization
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
# <<< nvm initialization

# Activate any uv-venv at then end, since its activation stores the $PATH-Env Variable up till this point.
# So calling `deactivate` removes $PATH changes, that were applied after its activation.
default_venv_location=./.venv/bin/activate
if [ -f $default_venv_location ];then
    # Attempt the initialization of a local venv, before falling back towards uv_base_venv
    # Mostly used in screen sessions of specific working directories.
    source $default_venv_location
elif [ -n "${BASE_UV_VENV_PATH:-}" ] && command -v activate_base_venv &> /dev/null;then
    # (Unquoted, `[ -n ]` on an empty var is a single-arg, always-true test —
    # that made a fresh install print "activate_base_venv: command not found".)
    activate_base_venv
fi
unset default_venv_location
