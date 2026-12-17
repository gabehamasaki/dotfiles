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

alias gs 'git status --short --branch'
alias gl 'git log --oneline --graph --decorate -15'
alias lg lazygit

alias d docker
alias dc 'docker compose'
alias dps 'docker ps'
alias dcu 'docker compose up -d'
alias dcd 'docker compose down'
alias dcl 'docker compose logs -f'

alias ccode claude
alias ocode opencode

alias k kubectl
alias kctx 'kubectl config current-context'
alias kctxs 'kubectl config get-contexts'
alias kgp 'kubectl get pods'
alias kgs 'kubectl get services'
alias kgd 'kubectl get deployments'
alias kgpa 'kubectl get pods --all-namespaces'
alias kgn 'kubectl get nodes -o wide'
alias kns 'kubectl config set-context --current --namespace'
alias kpctx 'kprod config current-context'
alias kpno 'kprod get nodes -o wide'
alias kpp 'kprod get pods'
alias kps 'kprod get services'
alias kpd 'kprod get deployments'
alias kpns 'kprod get namespaces'
alias kpi 'kprod get ingress'
alias kppa 'kprod get pods --all-namespaces'
alias kpsa 'kprod get services --all-namespaces'
alias kpda 'kprod get deployments --all-namespaces'
alias kpev 'kprod get events --sort-by=.lastTimestamp'
alias kpl 'kprod logs --follow'
alias kpdesc 'kprod describe'
alias tsup 'sudo tailscale up'
alias tsstatus 'tailscale status'
alias tsip 'tailscale ip -4'

function _tide_item_kprod
    set -l kubeconfig "$HOME/www/hinfra/.secrets/vps-1.kubeconfig"
    set -l label k8s
    if test -r "$kubeconfig"
        set -lx KUBECONFIG "$kubeconfig"
        set label prod
    end

    set -l context
    if not command kubectl config view --minify --output 'jsonpath={.current-context}/{..namespace}' 2>/dev/null | read -l context
        return
    end

    set context (string replace -r '/(|default)$' '' "$context")
    _tide_print_item kubectl "$tide_kubectl_icon $label " "$context"
end

if set -q tide_right_prompt_items
    set -l right_items $tide_right_prompt_items
    if contains -- kubectl $right_items
        set right_items (string replace -- kubectl kprod $right_items)
    else if not contains -- kprod $right_items
        set -a right_items kprod
    end
    if not contains -- kprod $tide_right_prompt_items; or contains -- kubectl $tide_right_prompt_items
        set -U tide_right_prompt_items $right_items
    end
end

if set -q _tide_right_items
    set -l active_right_items $_tide_right_items
    if contains -- kubectl $active_right_items
        set active_right_items (string replace -- kubectl kprod $active_right_items)
    else if not contains -- kprod $active_right_items
        set -a active_right_items kprod
    end
    set -g _tide_right_items $active_right_items
end

if test -x /mnt/c/Windows/System32/OpenSSH/ssh.exe
    alias wssh /mnt/c/Windows/System32/OpenSSH/ssh.exe
end

function vps
    if not set -q HINFRA_VPS_HOST
        echo "vps: configure the target first: set -U HINFRA_VPS_HOST user@vps-1" >&2
        return 2
    end

    if test -x /mnt/c/Windows/System32/OpenSSH/ssh.exe
        /mnt/c/Windows/System32/OpenSSH/ssh.exe "$HINFRA_VPS_HOST" $argv
    else
        command ssh "$HINFRA_VPS_HOST" $argv
    end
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
