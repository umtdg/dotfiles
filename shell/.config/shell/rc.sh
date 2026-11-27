# shared config for bash and zsh

GPT_TTY="$(tty)"
export GPG_TTY

# General aliases
alias df='df -h'
alias du='du -h'
alias vi='vim'
alias ls='ls --color=auto'
alias l='ls -lh --color=auto'
alias ll='ls -lhA --color=auto'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'
alias wget='wget -q --show-progress'
alias tmux='tmux -u -2'
alias top='btop'
alias ssh_hosts="grep -iP -A1 '^Host\s+' ~/.ssh/config"
alias osinfo='printf "'"%s %s"'" "$(grep "'"^NAME=.*$"'" /etc/os-release | xargs | cut -d"'"="'" -f2)" "$(uname -rm)"'
alias ps_by_mem="ps -eo pid,rss,comm= | awk '{proc[\$3]+=\$2} END {for (p in proc) {printf \"%-30s %10.2f MB\\n\", p, proc[p]/1024}}' | sort -k2nr | head -20"

# Git aliases
gls_preview='echo {} | cut -f 1 -d " " | xargs git show --color=always'
gls_str="git log --pretty=oneline --abbrev-commit | fzf --ansi --preview '$gls_preview'"
alias gls="$gls_str"

# NetworkManager aliases
alias nmc='nmcli c'
alias nml='nmcli c show'
alias nms='nmcli -c yes -f in-use,bssid,ssid,bars,security,chan,rate d wifi l --rescan yes'
alias nmccon='nmcli -a d wifi c'
alias nmcup='nmcli c up'
alias nmcdown='nmcli c down'
alias nmcdel='nmcli c delete'

# Docker aliases
alias dockup='sudo systemctl start docker.service'
alias dockdown='sudo systemctl stop docker.socket docker.service'
alias dockyeet='docker system prune -fa'
alias dockbuild='docker build -f ./Dockerfile -t'
alias dockpush='docker push'

# vim: ai et sw=4 ts=4 sts=4
