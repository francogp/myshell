#!/usr/bin/env bash

set -euo pipefail

OLD_UBUNTU=false
if [[ -r /etc/os-release ]] && grep -qE '^VERSION_ID="18\.04"' /etc/os-release; then
  echo "*** Old ubuntu detected ***"
  OLD_UBUNTU=true
fi

echo "Enter the terminal language (es_AR.UTF-8, en_US.UTF-8, etc ): "
read -r language

sudo locale-gen "${language}"
sudo update-locale "LANG=${language}"

mkdir -p "${HOME}/.myshell/mods/"

cat >"${HOME}/.myshell/mods/language.sh" <<EOF || exit 100
export LC_ALL="${language}"
export LANG="${language}"
export LANGUAGE="${language}"
export LC_NUMERIC="${language}"
export LC_TIME="${language}"
export LC_MONETARY="${language}"
export LC_PAPER="${language}"
export LC_IDENTIFICATION="${language}"
export LC_NAME="${language}"
export LC_ADDRESS="${language}"
export LC_TELEPHONE="${language}"
export LC_MEASUREMENT="${language}"
EOF

echo "**** Installing... ****"
sudo apt update && sudo apt install -y curl git zsh dnsutils rsync build-essential fontconfig || exit 100

# install icons for ls
architecture="$(dpkg --print-architecture)"
case "$architecture" in
armhf) echo "ARM detected, ignoring some configs" ;;
*) sudo bash "${HOME}/.myshell/github/dpkg-github.sh" -a "${architecture}" -i lsd-rs/lsd ;;
esac

# fix for old ubuntu fzf
if [[ "${OLD_UBUNTU}" == "true" ]]; then
  echo "* Applying old ubuntu patches"
  if [[ ! -d "${HOME}/.fzf" ]]; then
    echo "* fzf not found, trying to install..."
    git clone --depth 1 https://github.com/junegunn/fzf.git "${HOME}/.fzf" || exit 100
  fi
  "${HOME}/.fzf/install" || exit 100
else
  sudo apt install -y fzf bat || exit 100
fi

# removing old files
sudo rm -rf "${HOME}/.oh-my-zsh" || exit 100
read -r -p "***=== Press enter, then type 'exit' and enter, after next prompt!. ===*** " _
cd "${HOME}" && sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || exit 100
git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" || exit 100
git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" || exit 100

echo "**** installing starship... ****"

curl -fsSL https://starship.rs/install.sh | sh -s -- -y || exit 100

echo "**** Updating scripts and dotfiles... ****"

# find out which distribution we are running on
_distro=""
if [[ -r /etc/os-release ]]; then
  _distro="$(awk -F'=' '/^ID=/{ gsub(/"/, "", $2); print tolower($2) }' /etc/os-release)"
fi

# https://realjenius.com/2020/01/12/kde-neon-snap-apps-missing/
case "$_distro" in
*neon*)
  echo "Configuring KDE NEO fixes.."
  echo "# /etc/zsh/zprofile: system-wide .zprofile file for zsh(1).
#
# This file is sourced only for login shells (i.e. shells
# invoked with '-' as the first character of argv[0], and
# shells invoked with the -l flag.)
#
# Global Order: zshenv, zprofile, zshrc, zlogin

emulate sh -c 'source /etc/profile'
emulate sh -c 'source /etc/profile.d/apps-bin-path.sh'
" | sudo tee /etc/zsh/zprofile >/dev/null
  ;;
esac

if [[ -f "${HOME}/.myshell/mods/install.sh" ]]; then
  source "${HOME}/.myshell/mods/install.sh"
fi

bash "${HOME}/.myshell/update.sh" || exit 100

echo "************************  DONE  **********************************"
echo "**** Configure terminal to use this fonts: 'JetBrainsMono Nerd Font Mono Regular' ****"
echo "**** Configure editors to use this font: 'JetBrainsMono Nerd Font' ****"
echo "**** RESTART TERMINAL! ****"
