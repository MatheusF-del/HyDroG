#!/usr/bin/env bash
set -e

THEME_NAME="matheus-grub-theme"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="$SRC_DIR/theme"
THEME_DEST="/boot/grub/themes/$THEME_NAME"
GRUB_DEFAULT="/etc/default/grub"
BACKUP="/etc/default/grub.backup-matheus-theme"

echo "[1/5] Verificando tema..."

if [ ! -f "$THEME_SRC/theme.txt" ]; then
    echo "Erro: theme.txt não encontrado."
    exit 1
fi

if [ ! -f "$THEME_SRC/background.png" ]; then
    echo "Erro: background.png não encontrado."
    exit 1
fi

echo "[2/5] Criando backup de /etc/default/grub..."

if [ ! -f "$BACKUP" ]; then
    sudo cp "$GRUB_DEFAULT" "$BACKUP"
    echo "Backup criado em $BACKUP"
else
    echo "Backup já existe. Não será sobrescrito."
fi

echo "[3/5] Copiando tema para /boot/grub/themes..."

sudo mkdir -p /boot/grub/themes
sudo rm -rf "$THEME_DEST"
sudo cp -r "$THEME_SRC" "$THEME_DEST"

echo "[4/5] Configurando GRUB_THEME..."

if grep -q '^GRUB_THEME=' "$GRUB_DEFAULT"; then
    sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$THEME_DEST/theme.txt\"|" "$GRUB_DEFAULT"
elif grep -q '^#GRUB_THEME=' "$GRUB_DEFAULT"; then
    sudo sed -i "s|^#GRUB_THEME=.*|GRUB_THEME=\"$THEME_DEST/theme.txt\"|" "$GRUB_DEFAULT"
else
    echo "GRUB_THEME=\"$THEME_DEST/theme.txt\"" | sudo tee -a "$GRUB_DEFAULT" > /dev/null
fi

echo "[5/5] Gerando configuração do GRUB..."

sudo grub-mkconfig -o /boot/grub/grub.cfg

echo "Tema instalado com sucesso."
echo "Reinicie para testar."
echo "Se algo ficar errado, entre no sistema e rode ./uninstall.sh"
