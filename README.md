Omarchy shell configuration for Zsh shell.

## Architecture

Shared shell config (aliases, functions, environment, init) is pulled from [omadots](https://github.com/omacom-io/omadots) at package build time. This repo only contains the zsh-specific bits. Config is sourced directly from `/usr/share/` so package updates take effect immediately.

### Build

```mermaid
graph LR
    omadots[omadots] --> envs & aliases & functions & inits
    zsh_repo[omarchy-zsh] --> zoptions
    zsh_repo -->|templates| dotfiles["~/.zshrc, ~/.bashrc"]

    subgraph "/usr/share/omarchy-zsh/shell/"
        envs
        aliases
        functions
        inits
        zoptions
    end

    style omadots fill:#4a9,stroke:#333,color:#fff
    style zsh_repo fill:#68f,stroke:#333,color:#fff
    style zoptions fill:#68f,stroke:#333,color:#fff
    style envs fill:#4a9,stroke:#333,color:#fff
    style aliases fill:#4a9,stroke:#333,color:#fff
    style functions fill:#4a9,stroke:#333,color:#fff
    style inits fill:#4a9,stroke:#333,color:#fff
```

### Runtime

```mermaid
graph LR
    bashrc[~/.bashrc] -->|exec zsh| zshrc[~/.zshrc]
    zshrc --> zoptions & all
    all --> envs & aliases & functions & inits

    style zoptions fill:#68f,stroke:#333,color:#fff
    style envs fill:#4a9,stroke:#333,color:#fff
    style aliases fill:#4a9,stroke:#333,color:#fff
    style functions fill:#4a9,stroke:#333,color:#fff
    style inits fill:#4a9,stroke:#333,color:#fff
```

Green = shared (from omadots). Blue = zsh-specific (from this repo).

## Install

```bash
# Install the package
sudo pacman -S omarchy-zsh

# Set up zsh and make it your login shell
omarchy-setup-zsh
```

`omarchy-setup-zsh` installs your shell configuration and runs `chsh` to switch your login shell to zsh. If the switch fails, run `chsh -s /usr/bin/zsh` manually. Log out and back in for `$SHELL` to update. Until then, new Bash terminals can still launch zsh through `~/.bashrc`.

## fzf Keybindings

- **Ctrl+Alt+F** - Search files/directories
- **Ctrl+Alt+L** - Search Git Log
- **Ctrl+R** - Search command history
- **Ctrl+T** - Search files in current directory
- **Ctrl+Alt+V** - Search Variables
- **Alt+C** - cd into selected directory

## Customization

To add your own configuration or override defaults:

```bash
# Edit your .zshrc
nvim ~/.zshrc

# Add customizations at the bottom after the omarchy-zsh loading
```

User customizations in `~/.zshrc` take precedence over system defaults.

## Uninstall

To switch back to Bash, restore your original `~/.bashrc` from the `.bashrc.backup-*` file created on the first run. Later backups may already launch zsh. If you had no `.bashrc`, remove the one setup installed. If you changed your login shell to zsh, run `chsh -s /usr/bin/bash` and log out and back in before removing the package.

```bash
sudo pacman -R omarchy-zsh
```
