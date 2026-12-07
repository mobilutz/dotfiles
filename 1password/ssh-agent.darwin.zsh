# SSH keys live only in 1Password; point every tool (ssh, git, ssh-add) at its
# agent. Needs 1Password -> Settings -> Developer -> "Use the SSH Agent".
op_agent_sock="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
[[ -S $op_agent_sock ]] && export SSH_AUTH_SOCK=$op_agent_sock
unset op_agent_sock
