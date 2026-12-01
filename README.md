# myshell

My SHELL configurations for Linux (Zsh / Oh My Zsh + Starship) and Windows (PowerShell v7+ + Starship).

## Installation

### PowerShell v7+ (Windows)

If using SSH, and will contribute to the project, install using:
```powershell
winget install Git.Git
cd ~ && mkdir ~/.myshell && git clone git@github.com:francogp/myshell.git .myshell && pwsh .myshell/install.ps1
```

If just using these scripts, install using:
```powershell
winget install Git.Git
cd ~ && mkdir ~/.myshell && git clone https://github.com/francogp/myshell.git .myshell && pwsh .myshell/install.ps1
```

### Linux (Bash / Zsh)

If using SSH, and will contribute to the project, install using:
```bash
mkdir -p ~/.myshell && git clone git@github.com:francogp/myshell.git ~/.myshell && bash ~/.myshell/install.sh
```

If just using these scripts, install using:
```bash
mkdir -p ~/.myshell && git clone https://github.com/francogp/myshell.git ~/.myshell && bash ~/.myshell/install.sh
```

## Uninstallation (Linux)

To remove `myshell` configs, plugins, Starship, and restore Bash as the default shell:
```bash
bash ~/.myshell/uninstall.sh
```

## Aliases

```text
uos      = update OS (Linux)
rshell   = reinstall all from scratch
ushell   = update shell configs using LOCAL modifications
pshell   = pull changes and update shell configs
publicip = show public IP address
l / la / lla / lt = lsd shortcuts (Linux, non-ARM)
```

> Zsh uses `setopt CORRECT` (command-only spelling correction) and `alias sudo='sudo '` so your custom aliases also expand after `sudo`.

## Keybindings & Features

- **`Ctrl+H`:** Jump to a subdirectory using `fzf` (Linux Zsh).
- **`Ctrl+R`:** Reverse history search using `fzf` (Linux Zsh / PowerShell).
- **Prompt & Icons:** Starship prompt (`starship/starship.toml`) with distro/OS icon, disk usage indicator, `lsd` (`lsd-rs/lsd`), and the latest `JetBrainsMono` Nerd Font release (`ryanoasis/nerd-fonts`).

## Mods

Create a folder called `mods`, and place your extensions/mods there. Commits are ignored on that folder.

* If `mods/zshrc.sh` exists, that code will be injected in the main `.zshrc` BEFORE `starship` execution.
* If `mods/Microsoft.PowerShell_profile.ps1` exists, that code will be injected in the main `Microsoft.PowerShell_profile.ps1` BEFORE `starship` execution.
* If `mods/install.(sh|ps1)` exists, that code will be injected in `install.(sh|ps1)` at the end.
* If `mods/update.(sh|ps1)` exists, that code will be injected in `update.(sh|ps1)` at the end.

## Linting

Shell scripts follow the rules in `.shellcheckrc`:
```bash
shellcheck install.sh update.sh uninstall.sh github/dpkg-github.sh
```
