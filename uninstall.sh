#!/usr/bin/env bash

# Script para remover las instalaciones de myshell y volver a bash tradicional
# Ejecutar con: bash ~/.myshell/uninstall.sh

set -euo pipefail

echo "**** Iniciando desinstalación de myshell ****"

# Cambiar el shell por defecto a bash
echo "* Cambiando shell por defecto a bash..."
sudo usermod -s /bin/bash "$USER"

# Remover archivos de configuración copiados
echo "* Removiendo archivos de configuración..."
rm -f ~/.zshrc
rm -f ~/.p10k.zsh
rm -f ~/.nanorc
rm -f ~/.config/neofetch/config.conf
rm -f ~/.config/starship.toml
sudo rm -f /root/.zshrc
sudo rm -f /root/.p10k.zsh
sudo rm -f /root/.nanorc
sudo rm -f /root/.config/neofetch/config.conf
sudo rm -f /root/.config/starship.toml

# Remover directorios instalados
echo "* Removiendo directorios de oh-my-zsh y fzf..."
rm -rf ~/.oh-my-zsh
rm -rf ~/.fzf
sudo rm -rf /root/.oh-my-zsh

# Remover fuentes instaladas (opcional, ya que podrían usarse en otros lugares)
echo "* Removiendo fuentes instaladas..."
rm -f ~/.local/share/fonts/JetBrains*

# Desinstalar paquetes instalados por myshell
echo "* Desinstalando paquetes..."
sudo apt remove -y zsh fzf bat lsd || true
sudo apt autoremove -y || true

# Desinstalar starship (instalado vía script, no apt)
echo "* Desinstalando starship..."
STARSHIP_PATH="$(command -v starship || true)"
if [[ -n "$STARSHIP_PATH" ]]; then
  sudo rm -f "$STARSHIP_PATH" || true
else
  echo "  Starship no encontrado en PATH, omitiendo..."
fi

# Remover el directorio .myshell si se desea (comentado por defecto)
# echo "* Removiendo directorio .myshell..."
# rm -rf ~/.myshell

# Revertir locale a uno por defecto (opcional)
# echo "* Revirtiendo locale..."
# sudo update-locale LANG=en_US.UTF-8
# rm -f ~/.myshell/mods/language.sh

echo "**** Desinstalación completada ****"
echo "Reinicia la terminal o ejecuta 'exec bash' para aplicar cambios."
echo "Si deseas remover completamente .myshell, ejecuta: rm -rf ~/.myshell"