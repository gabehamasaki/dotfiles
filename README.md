![nvim screenshot](./images/screenshot-neovim.png)

# Gabriel Hamasaki's dotfiles

My personal dotfiles, used daily on **WSL2 (Ubuntu)**.

> Based on [Takuya's dotfiles](https://github.com/craftzdog/dotfiles) by [Takuya Matsuyama (@craftzdog)](https://github.com/craftzdog).
> Huge thanks to him for sharing his setup — most of the configuration here is his work.

**Warning**: Don’t blindly use my settings unless you know what that entails. Use at your own risk!

## Contents

Managed with [chezmoi](https://www.chezmoi.io/).

- Neovim config
- tmux config
- Ghostty config
- git and lazygit config
- fish config
- PowerShell config
- Homebrew, apt, Scoop and winget package lists

## Install (WSL2 / Ubuntu)

```sh
# Installs chezmoi, prompts for name/email/GitHub username, and applies this repo's setup
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply gabehamasaki
```

On Ubuntu, the command installs:

- `apt-packages.txt`, including the complete PHP, Python, Ruby and native build prerequisites.
- Every version in `.tool-versions` via asdf: PHP, Node.js, Go, Rust/Cargo, Java 21/25, Maven, Gradle and Quarkus CLI.
- Every tool in `~/.config/mise/config.toml`: Bun, ghq, Python, Ruby, Helm, kubectl and Kustomize.
- Docker Engine, GitHub CLI, Ansible and its collections, Tailscale, kubeseal, Neovim, lazygit, Claude Code, OpenCode, other global npm packages and Fish plugins.
- `~/www/hinfra` and the private `~/www/hinfra-workloads` clone, plus the local `hinfra` CLI and its config.
- Neovim plugins, language servers and Treesitter parsers automatically on Neovim's first start.
- Fish becomes the default login shell after apt installs it; open a new WSL/terminal session to start using it.

The private workloads clone prompts for GitHub web authentication when needed. The cluster kubeconfig is intentionally not downloaded or generated: put the private `vps-1.kubeconfig` at `~/www/hinfra/.secrets/vps-1.kubeconfig`, then connect to the tailnet with `tsup`. The other package manifests are also applied on their platforms: `Brewfile` on macOS, and `scoop.json`/`winget.json` on Windows.

Docker Engine runs natively (no Docker Desktop): `run_once_after_install-docker.sh` adds Docker's official apt repo, installs `docker-ce` + buildx/compose plugins, adds you to the `docker` group and enables the service via systemd. On WSL, enable `[boot] systemd=true` in `/etc/wsl.conf`. Log out/in (or `wsl --shutdown`) afterwards to use Docker without sudo.

GitHub CLI comes from its official apt repo (`run_once_after_install-gh.sh`), since the distro package is outdated. The setup authenticates it interactively only when it needs access to the private workloads repository.

On WSL2, the GitHub SSH setup can use the Windows 1Password SSH agent without copying private keys into Linux. Enable **Settings → Developer → Use the SSH agent** in the Windows 1Password app and create or select an SSH key there. On the next `chezmoi apply`, the setup registers the selected public key with GitHub and configures Git to use Windows OpenSSH; `wssh -T git@github.com` tests the connection. If multiple keys are available, it asks which one to register. GitHub CLI may request permission to manage SSH keys once.

Neovim >= 0.12 and lazygit are not on apt, so `run_once_after_install-nvim-deps.sh` installs them from GitHub releases (Neovim into `/opt`, lazygit into `~/.local/bin`). `tree-sitter-cli` and the language servers are installed by mason on first nvim start.

Java: jdtls (mason) needs JDK 25 to run, so keep a `temurin-25*` JDK in `.tool-versions`; projects can use 21 (`after/lsp/jdtls.lua` registers both).

Machine-specific fish settings (asdf, PATH tweaks, etc.) go in `~/.config/fish/config-local.fish`, which is not tracked.

### WSL notes

- Install a Nerd Font (e.g. BlexMono Nerd Font) on **Windows** and select it in Windows Terminal, otherwise icons render as boxes.

### Infrastructure shortcuts

- `cwww`, `cinfra`, `cworkloads` - move to `~/www` or either repository.
- `k`, `kgp`, `kgs`, `kgd`, `kctx`, `kns` - common kubectl commands.
- `kprod <args...>` - run kubectl against the hinfra kubeconfig without changing the default context.
- `tsup`, `tsstatus` - connect to Tailscale and check its status.

The local `hinfra` CLI config points to both repositories and selects `workloads-root` for ArgoCD operations.
The `ghq` cache and `gwq` worktrees are rooted under `~/www` as well.

## Neovim setup

### Requirements

- Neovim >= **0.12** (plugins are managed with the built-in `vim.pack`)
- Git
- [lazygit](https://github.com/jesseduffield/lazygit) **_(optional)_**
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) and a **C** compiler for `nvim-treesitter`
- for the [snacks.nvim](https://github.com/folke/snacks.nvim) picker:
  - **live grep**: [ripgrep](https://github.com/BurntSushi/ripgrep)
  - **find files**: [fd](https://github.com/sharkdp/fd)
- a terminal that supports true color and _undercurl_
- [Solarized Osaka](https://github.com/craftzdog/solarized-osaka.nvim)

## Terminal setup

- [tmux](https://github.com/tmux/tmux) - Terminal multiplexer
- [Ghostty](https://ghostty.org/) - Terminal emulator (macOS/Linux desktop)

## Shell setup

- [Fish shell](https://fishshell.com/)
- [Fisher](https://github.com/jorgebucaran/fisher) - Plugin manager
- [Tide](https://github.com/IlanCosman/tide) - Shell theme
- [z for fish](https://github.com/jethrokuan/z) - Directory jumping
- [Eza](https://github.com/eza-community/eza) - `ls` replacement
- [ghq](https://github.com/x-motemen/ghq) - Local Git repository organizer
- [fzf](https://github.com/PatrickF1/fzf.fish) - Interactive filtering

## Keeping up with upstream

```sh
chezmoi cd
git fetch upstream   # upstream = https://github.com/craftzdog/dotfiles
git merge upstream/master
chezmoi apply
```

## Learn more (by Takuya)

1. [My Neovim setup](https://www.youtube.com/watch?v=fFHlfbKVi30)
   - [Article version](https://www.devas.life/effective-neovim-setup-for-web-development-towards-2024/)
1. [My dev workflow using tmux and vim](https://www.youtube.com/watch?v=sSOfr2MtRU8&list=PLxQA0uNgQDCICMRwlOzWAZBPL05XBC_br&index=10)
1. [A productive command-line Git workflow for indie app developers](https://www.youtube.com/watch?v=qKpY7t5m35k&list=PLxQA0uNgQDCICMRwlOzWAZBPL05XBC_br&index=4)
   - [Blogpost](https://dev.to/craftzdog/a-productive-command-line-git-workflow-for-indie-app-developers-k7d)
1. [My Fish shell workflow for coding](https://www.youtube.com/watch?v=KKxhf50FIPI)

Check out his app [Inkdrop](https://www.inkdrop.app/) and his newsletter [devas.life](https://www.devas.life/).

## Author

Gabriel Hamasaki — [@gabehamasaki](https://github.com/gabehamasaki)
