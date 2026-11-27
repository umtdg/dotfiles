# shared login environment for bash and zsh

function insert_path() {
    local new_path="$1"
    local prepend="$2"

    case ":$PATH:" in
        *:"$new_path":*) ;;
        *)
            if [ -z "$prepend" ]; then
                PATH="${PATH:+$PATH:}$new_path"
            else
                PATH="$new_path${PATH:+:$PATH}"
            fi
            ;;
    esac
}

insert_path "$HOME/bin"
insert_path "$HOME/.local/bin"
insert_path "$HOME/.cargo/bin"
insert_path "$HOME/.yarn/bin"
insert_path "$HOME/.local/share/pnpm/bin"

export EDITOR=nvim
export VISUAL=nvim
export MANPAGER="less -R --use-color -Dd+r -Du+b"

export LESS='-iFNR --use-color -Dd+r$Du+b'
export LESS_TERMCAP_mb=$'\E[1;31m'
export LESS_TERMCAP_md=$'\E[1;36m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_so=$'\E[01;33m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_us=$'\E[1;32m'
export LESS_TERMCAP_ue=$'\E[0m'

export CMAKE_C_COMPILER_LAUNCHER=ccache
export CMAKE_CXX_COMPILER_LAUNCHER=ccache

export PATH

# vim: ai et sw=4 ts=4 sts=4
