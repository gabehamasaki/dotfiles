![Configuração do Neovim](./images/screenshot-neovim.png)

# Dotfiles do Gabriel

Configurações pessoais para desenvolvimento, usadas principalmente no **WSL2 com Ubuntu**. O repositório é gerenciado pelo [chezmoi](https://www.chezmoi.io/).

Este setup reúne configurações de Fish, Git, Neovim, tmux, Ghostty e PowerShell, além de automatizar a instalação de ferramentas de desenvolvimento e o ambiente local dos projetos de infraestrutura.

> A configuração original do Neovim e parte dos dotfiles foram baseadas no trabalho de [Takuya Matsuyama (@craftzdog)](https://github.com/craftzdog/dotfiles). Obrigado por compartilhar!

## Instalação rápida: Ubuntu / WSL2

Execute no Ubuntu/WSL:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply gabehamasaki
```

O chezmoi perguntará seu nome, e-mail e usuário do GitHub. O setup usa `sudo` para instalar pacotes e configurar serviços. Para a instalação do Docker no WSL, o systemd precisa estar habilitado em `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

Depois de habilitá-lo, reinicie a distribuição pelo Windows com `wsl --shutdown` e execute o comando de instalação novamente.

### O que é instalado no Ubuntu

- Pacotes do `apt-packages.txt`, incluindo compiladores e pré-requisitos nativos de PHP, Python e Ruby.
- Versões do `.tool-versions` via asdf: PHP, Node.js, Go, Rust/Cargo, Java, Maven, Gradle e Quarkus CLI.
- Ferramentas do mise: Bun, ghq, Python, Ruby, Helm, kubectl e Kustomize.
- Docker Engine, GitHub CLI, Ansible e collections, Tailscale, kubeseal, Neovim, lazygit e plugins do Fish.
- Claude Code, OpenCode e ferramentas globais de npm.
- Repositórios de infraestrutura em `~/www`, CLI `hinfra` e sua configuração local.
- Fish como shell de login, após sua instalação.

O hook do Fish instala os plugins e configura o prompt. O Neovim instala seus plugins, parsers Tree-sitter e ferramentas LSP na primeira inicialização.

## Acessos que precisam da sua conta

Alguns recursos exigem autenticação ou arquivos privados; o setup não inventa nem versiona esses dados:

- **GitHub:** o clone privado de `hinfra-workloads` inicia o login web do `gh` se necessário.
- **Chave SSH / 1Password no WSL:** ative o SSH Agent em *Settings → Developer → Use the SSH agent* no 1Password para Windows. No próximo `chezmoi apply`, a chave pública disponível pode ser registrada no GitHub; a chave privada não é copiada para o WSL. O usuário precisa autorizar o escopo do GitHub CLI quando solicitado.
- **Tailscale:** conecte à sua conta com `tsup`.
- **Kubeconfig:** coloque o kubeconfig válido em `~/www/hinfra/.secrets/vps-1.kubeconfig`, com permissão `600`. Esse arquivo contém credenciais e não deve ser enviado ao Git. Para o cluster atual, use no campo `server` o endpoint HTTPS que funciona para o seu VPS, por exemplo `https://<host-do-vps>:6443`.
- **SSH para o VPS:** configure seu destino no Fish uma vez: `set -U HINFRA_VPS_HOST usuario@host-do-vps`. Use o nome DNS/IP e o usuário SSH fornecidos pela Hostinger. No WSL, o atalho usa o OpenSSH do Windows para aproveitar o agente 1Password.

## Atalhos do Fish (Linux)

### Projetos e navegação

| Atalho | Ação |
| --- | --- |
| `cwww` | Ir para `~/www` |
| `cinfra` | Ir para `~/www/hinfra` |
| `cworkloads` | Ir para `~/www/hinfra-workloads` |
| `Ctrl+F` | Abrir seletor fuzzy de diretórios e repositórios |

### Infraestrutura, Tailscale e Kubernetes

| Atalho | Ação |
| --- | --- |
| `vps [args...]` | Conectar ao VPS configurado em `HINFRA_VPS_HOST`; argumentos extras são passados ao SSH |
| `tsup` / `tsstatus` / `tsip` | Conectar ao Tailscale / ver status / mostrar IP Tailscale |
| `k` | Executar kubectl com o contexto padrão |
| `kctx` / `kctxs` | Mostrar contexto atual / listar contextos |
| `kgp`, `kgs`, `kgd` | Listar pods, services ou deployments no contexto padrão |
| `kgpa`, `kgn` | Listar pods em todos os namespaces / listar nós |
| `kns <namespace>` | Trocar o namespace do contexto padrão |
| `kprod <comando...>` | Executar kubectl usando exclusivamente o kubeconfig de `hinfra` |
| `kpctx`, `kpno` | Contexto atual e nós usando o kubeconfig de produção |
| `kpp`, `kps`, `kpd`, `kpns`, `kpi` | Pods, services, deployments, namespaces e ingress no contexto de produção |
| `kppa`, `kpsa`, `kpda` | Pods, services ou deployments de todos os namespaces em produção |
| `kpl <pod>`, `kpdesc <tipo> <nome>`, `kpev` | Logs em follow, descrição de recurso e eventos recentes de produção |

O prompt Tide mostra o contexto selecionado no kubeconfig de produção, com o rótulo `prod`. Se esse arquivo não existir, o indicador tenta usar o kubeconfig padrão do kubectl, identificado como `k8s`. O indicador mostra o contexto selecionado, não verifica se o cluster está acessível.

Exemplos:

```fish
set -U HINFRA_VPS_HOST usuario@host-do-vps
vps
kprod get nodes
kprod get pods -n argocd
kpctx
kpp -n argocd
kpl meu-pod -n argocd
kpdesc deployment meu-deployment -n argocd
```

`kprod` não altera o contexto padrão do kubectl. Ele falha com uma mensagem explícita se o kubeconfig não estiver no caminho esperado.

### Git, Docker e ferramentas de código

| Atalho | Ação |
| --- | --- |
| `gs` / `gl` / `lg` | Status Git / histórico compacto / lazygit |
| `d` / `dc` / `dps` | Docker / Docker Compose / containers em execução |
| `dcu` / `dcd` / `dcl` | Compose up em background / down / logs em follow |
| `ccode` / `ocode` | Claude Code / OpenCode |

O Git também tem aliases como `g st`, `g co`, `g ci`, `g ps` e `g pl` (status, checkout, commit, push e pull).

## Outros sistemas

O foco do setup automatizado de um comando é Ubuntu/WSL2. As configurações de pacotes para outras plataformas ficam nos manifests:

- **macOS:** `Brewfile`, aplicado por `run_onchange_install-homebrew-packages.sh.tmpl`.
- **Windows:** `scoop.json` e `winget.json`, aplicados pelos scripts PowerShell do chezmoi.

O Fish Linux contém os atalhos de infraestrutura descritos acima. A configuração de Fish para macOS e Windows mantém ajustes específicos de cada plataforma.

## Organização do repositório

- `dot_config/`: configurações de Fish, Git, mise, Neovim, tmux, Ghostty, lazygit e outras ferramentas.
- `dot_tool-versions`: versões de linguagens e toolchains gerenciadas pelo asdf.
- `apt-packages.txt`, `Brewfile`, `scoop.json`, `winget.json`: manifests de pacotes por plataforma.
- `run_*`: automações idempotentes do chezmoi para instalar dependências e preparar os ambientes.
- `bin/`: utilitários pessoais instalados no `PATH`.

## Atualizar e aplicar

Para atualizar a cópia-fonte e aplicar as mudanças:

```sh
chezmoi update
```

Para reaplicar apenas as configurações já disponíveis localmente:

```sh
chezmoi apply
```

Para revisar o que será alterado antes de aplicar:

```sh
chezmoi diff
```

Configurações específicas da máquina podem ser colocadas em `~/.config/fish/config-local.fish`, que não é gerenciado pelo chezmoi.

## Neovim e terminal

- Neovim 0.12+ usa o gerenciador de plugins integrado `vim.pack`.
- Ghostty e tmux são os terminais e multiplexador usados neste setup.
- No WSL, instale uma Nerd Font no Windows Terminal (por exemplo, BlexMono Nerd Font) para exibir os ícones.

## Créditos

Gabriel Hamasaki — [@gabehamasaki](https://github.com/gabehamasaki)
