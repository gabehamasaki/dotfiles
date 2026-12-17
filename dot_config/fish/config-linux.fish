if type -q eza
    alias ll "eza -l -g --icons=auto"
    alias lla "ll -a"
end

alias fd fdfind

fish_add_path /opt/nvim-linux-x86_64/bin

# asdf (binary installed with `go install`)
fish_add_path ~/.asdf/shims
if test -f ~/.asdf/plugins/golang/set-env.fish
    source ~/.asdf/plugins/golang/set-env.fish
end
if test -f ~/.asdf/plugins/java/set-java-home.fish
    source ~/.asdf/plugins/java/set-java-home.fish
end

function cwww
    cd "$HOME/www"
end

function cinfra
    cd "$HOME/www/hinfra"
end

function cworkloads
    cd "$HOME/www/hinfra-workloads"
end

alias k kubectl
alias kctx 'kubectl config current-context'
alias kgp 'kubectl get pods'
alias kgs 'kubectl get services'
alias kgd 'kubectl get deployments'
alias kns 'kubectl config set-context --current --namespace'
alias tsup 'sudo tailscale up'
alias tsstatus 'tailscale status'

if test -x /mnt/c/Windows/System32/OpenSSH/ssh.exe
    alias wssh /mnt/c/Windows/System32/OpenSSH/ssh.exe
end

function kprod
    set -l kubeconfig "$HOME/www/hinfra/.secrets/vps-1.kubeconfig"
    if not test -r "$kubeconfig"
        echo "kprod: kubeconfig not found at $kubeconfig" >&2
        return 1
    end
    set -lx KUBECONFIG "$kubeconfig"
    command kubectl $argv
end
