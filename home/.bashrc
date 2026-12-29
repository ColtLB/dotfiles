# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Aliases
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias gitcom='git add -A && git commit -m'
alias mkexec="chmod +x"

# Terminal prompt
PS1='[\u@\h \W]\$ '

# SSH agent
export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/ssh-agent.socket}"
