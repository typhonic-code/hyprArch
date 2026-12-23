# Keep any prompt already configured in .zshrc.
if [[ -z $PROMPT || $PROMPT == '%m%# ' ]]; then
    if (( $+commands[starship] )); then
        eval "$(starship init zsh)"
    else
        PROMPT='%F{green}%2~%f %(?.%F{green}.%F{red})%#%f '
    fi
fi

if command -v eza >/dev/null; then
    alias ls='eza'
    alias la='eza -a'
    alias ll='eza -lh'
    alias lla='eza -lah'
fi

if (( ! $+aliases[sa] && ! $+functions[sa] )); then
    function sa {
        emulate -L zsh
        local key
        local -a keys
        for key in ~/.ssh/id_rsa ~/.ssh/id_ed25519; do
            [[ -f $key ]] && keys+=("$key")
        done
        if (( ! ${#keys} )); then
            print -u2 'No id_rsa or id_ed25519 found in ~/.ssh'
            return 1
        fi
        ssh-add "${keys[@]}" "$@"
    }
fi

if (( SAVEHIST == 0 )); then
    HISTFILE=${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history}
    SAVEHIST=10000
    (( HISTSIZE >= SAVEHIST )) || HISTSIZE=$SAVEHIST
    setopt APPEND_HISTORY HIST_IGNORE_DUPS
fi

# Yazi writes the final directory when quitting with q, and skips it with Q.
function y {
    emulate -L zsh
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXXXX) || return
    {
        command yazi "$@" --cwd-file="$tmp" || return $?
        IFS= read -r -d '' cwd < "$tmp" || true
        if [[ -d $cwd && $cwd != $PWD ]]; then
            builtin cd -- "$cwd"
        fi
    } always {
        command rm -f -- "$tmp"
    }
}

if (( ! $+functions[compdef] )); then
    autoload -Uz compinit
    compinit -i
fi

if [[ -f ${XDG_CONFIG_HOME:-$HOME/.config}/zsh/private.env && -r ${XDG_CONFIG_HOME:-$HOME/.config}/zsh/private.env ]]; then
    () {
        setopt localoptions allexport
        source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/private.env"
    }
fi
