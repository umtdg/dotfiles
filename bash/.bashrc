# bash specific rc

case $- in
	*i*) ;;
    *) return ;;
esac

source "$HOME/.config/shell/rc.sh"

# History
HISTSIZE=20000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T'
shopt -s histappend histverify

# Options
shopt -s autocd checkwinsize globstar
set -o notify

if [ "$EUID" -eq 0 ]; then
    PS1='\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]# '
else
    PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
fi

command -v fzf >/dev/null && eval "$(fzf --bash)"

# vim: ai et sw=4 ts=4 sts=4
