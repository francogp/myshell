#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
font_tmp=""
trap 'rm -rf -- "${font_tmp}"' EXIT

echo "**** Updating ... ****"

echo "* configs.."
rsync -ahzc "${HOME}/.myshell/zsh/.zshrc" "${HOME}/" || exit 100
rsync -ahzc "${HOME}/.myshell/dotfiles/.nanorc" "${HOME}/" || exit 100
sudo rsync -ahzc "${HOME}/.myshell/zsh/.zshrc" "/root/" || exit 100
sudo rsync -ahzc "${HOME}/.myshell/dotfiles/.nanorc" "/root/" || exit 100
if command -v neofetch >/dev/null 2>&1; then
  mkdir -p "${HOME}/.config/neofetch/" || exit 100
  sudo mkdir -p "/root/.config/neofetch/" || exit 100
  rsync -ahzc "${HOME}/.myshell/dotfiles/neofetch.conf" "${HOME}/.config/neofetch/config.conf" || exit 100
  sudo rsync -ahzc "${HOME}/.myshell/dotfiles/neofetch.conf" "/root/.config/neofetch/config.conf" || exit 100
fi

echo "* autosuggestions.."
git -C "${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" pull || exit 100
if [[ -d "/root/.oh-my-zsh/custom/plugins/zsh-autosuggestions" ]]; then
  sudo git -C "/root/.oh-my-zsh/custom/plugins/zsh-autosuggestions" pull
fi

echo "* highlighting.."
git -C "${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" pull || exit 100
if [[ -d "/root/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" ]]; then
  sudo git -C "/root/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting" pull
fi

# update icons for ls
architecture="$(dpkg --print-architecture)"
case "$architecture" in
armhf) echo "ARM detected, ignoring some configs" ;;
*) sudo bash "${HOME}/.myshell/github/dpkg-github.sh" -a "${architecture}" -i lsd-rs/lsd ;;
esac

echo "* starship.."
mkdir -p "${HOME}/.config" || exit 100
sudo mkdir -p "/root/.config" || exit 100
cp "${SCRIPT_DIR}/starship/starship.toml" "${HOME}/.config/starship.toml" || exit 100
sudo cp "${SCRIPT_DIR}/starship/starship.toml" "/root/.config/starship.toml" || exit 100

installed_starship=""
if command -v starship >/dev/null 2>&1; then
  installed_starship="$(starship --version | awk 'NR==1 { print $2 }')"
fi
latest_starship_url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/starship/starship/releases/latest || true)"
latest_starship="${latest_starship_url##*/v}"

if [[ -n "$installed_starship" && -n "$latest_starship" && "$installed_starship" == "$latest_starship" ]]; then
  echo "starship (${installed_starship}) is already up to date"
elif [[ -z "$latest_starship" && -n "$installed_starship" ]]; then
  echo "Warning: could not check latest starship release; keeping ${installed_starship}"
else
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y || exit 100
fi

echo "* fonts.."
mkdir -p "${HOME}/.local/share/fonts" || exit 100
font_tmp="$(mktemp -d)" || exit 100
curl -fsSLo "${font_tmp}/JetBrainsMono.tar.xz" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" || exit 100
tar -xJf "${font_tmp}/JetBrainsMono.tar.xz" -C "${HOME}/.local/share/fonts" --wildcards '*.ttf' || exit 100
rm -rf -- "${font_tmp}"
font_tmp=""
fc-cache -f -v || exit 100

if [[ -f "${HOME}/.myshell/mods/update.sh" ]]; then
  source "${HOME}/.myshell/mods/update.sh"
fi

echo "
**************************
if you manually run update.sh, RUN THIS COMMANDS!
omz update && omz reload    
**************************
"
