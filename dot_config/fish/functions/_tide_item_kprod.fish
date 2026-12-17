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
