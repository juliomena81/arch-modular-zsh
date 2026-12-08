### https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/archlinux/archlinux.plugin.zsh
# Pacman - https://wiki.archlinux.org/index.php/Pacman_Tips
alias pacupg='sudo pacman -Syu'
alias pacin='sudo pacman -S'
alias paclean='sudo pacman -Sc'
alias pacins='sudo pacman -U'
alias paclr='sudo pacman -Scc'
alias pacre='sudo pacman -R'
alias pacrem='sudo pacman -Rns'
alias pacrep='pacman -Si'
alias pacreps='pacman -Ss'
alias pacloc='pacman -Qi'
alias paclocs='pacman -Qs'
alias pacinsd='sudo pacman -S --asdeps'
alias pacmir='sudo pacman -Syy'
alias paclsorphans='pacman -Qdt'
alias pacrmorphans='sudo pacman -Rs $(pacman -Qtdq)'
alias pacfileupg='sudo pacman -Fy'
alias pacfiles='pacman -F'
alias pacls='pacman -Ql'
alias pacown='pacman -Qo'
alias pacupd="sudo pacman -Sy"

# Paru https://github.com/Morganamilo/paru
if (($+commands[paru])); then
    alias puclean='paru -Sc'
    alias puclr='paru -Scc'
    alias pufiles='paru -F'
    alias puin='paru -S'
    alias puins='paru -U'
    alias puinsd='paru -S --asdeps'
    alias puloc='paru -Qi'
    alias pulocs='paru -Qs'
    alias pulst='paru -Qe'
    alias pumir='paru -Syy'
    alias puorph='paru -Qtd'
    alias pure='paru -R'
    alias purem='paru -Rns'
    alias purep='paru -Si'
    alias pureps='paru -Ss'
    alias puupd='paru -Sy'
    alias puupg='paru -Syu'
    alias pusu='paru -Syu --noconfirm'
fi

# Listing and navigation
alias ls='eza --icons --group-directories-first'
alias la='eza -la --icons --group-directories-first --git'
alias ll='eza -l --icons --group-directories-first --git'
alias lh='eza -lh --icons --group-directories-first'
alias tree='eza --tree --icons --level=2'
alias lt='eza --tree --icons --level=3'
alias ftree='fzf --preview "eza --tree --color=always {}" --preview-window=right:50%'
alias ...='cd ../..'
alias ....='cd ../../..'

# Reading and search
alias grep='grep --color=auto'
alias cat='bat --style=header,grid,numbers'
alias catp='bat -p'

# System and utilities
alias top='btop'
alias df='duf'
alias du='ncdu -x'
alias cp='cp -i --reflink=auto'
alias cpr='rsync -ah --info=progress2'
alias mv='mv -iv'
alias mkdir='mkdir -pv'
alias help='tldr'
alias ffmpeg='ffmpeg -hide_banner'
alias v='nvim'
alias free='free -h'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias ports='ss -tulpn'
alias myip='curl -s https://ifconfig.me'
alias jctl='journalctl -p 3 -xb'
alias jfollow='journalctl -f'
alias scf='systemctl --failed'
alias reload='exec zsh'

# Git
alias g='git'
alias gs='git status'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gco='git checkout'
alias gb='git branch'
alias gp='git push'
alias gpl='git pull --rebase'

# Zellij
alias zd='zj dev'       # layout dev (nvim + shell)
alias zy='zj yazi-nvim' # layout yazi + nvim
alias zs='zellij'       # clean session
alias zl='zj -l'        # list of layouts and sessions
alias zk='zellij kill-session'
alias zka='zellij kill-all-sessions'

# trash-cli
alias rm="trash-put -fRi"
alias list="trash-list"
alias restore="trash-restore"
alias empty="trash-empty"
