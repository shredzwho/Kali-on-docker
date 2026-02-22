export ZSH="/home/kali/.oh-my-zsh"
ZSH_THEME="agnoster"
plugins=(git python pip sudo colorize)
source $ZSH/oh-my-zsh.sh

# Aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias cls='clear'
alias update='sudo apt update && sudo apt upgrade -y'
alias py='python3'
alias pip='pip3'

# Paths
export PATH="$HOME/.local/bin:$PATH"
export WORKSPACE="/workspace"

# Welcome banner
echo ""
echo "  ██╗  ██╗ █████╗ ██╗     ██╗"
echo "  ██║ ██╔╝██╔══██╗██║     ██║"
echo "  █████╔╝ ███████║██║     ██║"
echo "  ██╔═██╗ ██╔══██║██║     ██║"
echo "  ██║  ██╗██║  ██║███████╗██║"
echo "  ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝"
echo "  Kali Linux in Docker 🐉"
echo "  Workspace: /workspace"
echo ""
