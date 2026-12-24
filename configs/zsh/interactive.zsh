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
    if [[ ! -o incappendhistory && ! -o incappendhistorytime ]]; then
        setopt SHARE_HISTORY
    fi
    setopt EXTENDED_HISTORY HIST_IGNORE_DUPS HIST_FIND_NO_DUPS HIST_SAVE_NO_DUPS
fi

if ! whence -w shortcuts >/dev/null; then
    function shortcuts {
        "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/shortcut-help.py" --terminal "$@"
    }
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

# Keep custom bindings and operate only on the active editing map.
() {
    local key widget current
    for widget in up-line-or-beginning-search down-line-or-beginning-search; do
        if (( ! ${+widgets[$widget]} )); then
            autoload -Uz "$widget"
            zle -N "$widget"
        fi
    done

    for key widget in \
        '^[[1;5D' backward-word '^[[1;5C' forward-word \
        '^H' backward-kill-word '^[[3;5~' kill-word \
        '^[[H' beginning-of-line '^[OH' beginning-of-line \
        '^[[F' end-of-line '^[OF' end-of-line \
        '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search \
        '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search \
        '^I' expand-or-complete '^[[Z' reverse-menu-complete
    do
        current=$(bindkey "$key")
        case ${current##* } in
            undefined-key|backward-delete-char|vi-backward-delete-char|up-line-or-history|down-line-or-history)
                bindkey "$key" "$widget" ;;
        esac
    done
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

# Try exact completion first, then ignore case.
zstyle -m ':completion:*' matcher-list '*' || \
    zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle -m ':completion:*' menu '*' || zstyle ':completion:*' menu select

if (( $+commands[fzf] && ! $+widgets[fzf-history-widget] )); then
    eval "$(fzf --zsh)"
fi
if (( $+commands[zoxide] && ! $+functions[z] && ! $+aliases[z] )); then
    eval "$(zoxide init zsh)"
fi

# Load highlighting last so it sees the other line editor widgets.
if (( ! $+functions[_zsh_autosuggest_start] )); then
    if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
        source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    elif [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
        source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    fi
fi
if (( ! $+functions[_zsh_highlight] )); then
    if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
        source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    elif [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
        source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    fi
fi
