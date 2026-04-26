#!/usr/bin/env bash
set -e

THEME_NAME="matheus-grub-theme"
THEME_DEST="/boot/grub/themes/$THEME_NAME"
GRUB_DEFAULT="/etc/default/grub"
BACKUP="/etc/default/grub.backup-matheus-theme"

echo "[1/4] Removendo pasta do tema..."

if [ -d "$THEME_DEST" ]; then
    sudo rm -rf "$THEME_DEST"
fi

echo "[2/4] Restaurando /etc/default/grub..."

if [ -f "$BACKUP" ]; then
    sudo cp "$BACKUP" "$GRUB_DEFAULT"
    echo "Backup restaurado."
else
    echo "Backup não encontrado. Comentando GRUB_THEME."
    sudo sed -i 's|^GRUB_THEME=.*|#GRUB_THEME=""|' "$GRUB_DEFAULT"
fi

echo "[3/4] Gerando GRUB novamente..."

sudo grub-mkconfig -o /boot/grub/grub.cfg

echo "[4/4] Tema removido com sucesso."
