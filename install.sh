#!/usr/bin/env bash
set -e

# ==========================================================
# Instalador do tema customizado do GRUB
# Tema: HyDroG
# ==========================================================

THEME_NAME="HyDroG"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="$SRC_DIR/theme"
THEME_DEST="/boot/grub/themes/$THEME_NAME"

GRUB_DEFAULT="/etc/default/grub"
GRUB_CFG="/boot/grub/grub.cfg"
BACKUP="/etc/default/grub.backup-HyDroG"


# ==========================================================
# Fontes Custons (Realocar Diretorio)
# ==========================================================

FONT_TTF="/home/matheus/Downloads/Baumans-Regular.ttf"
FONT_DIR="$THEME_SRC/fonts"
FONT_NAME="Baumans-Regular-16.pf2"
FONT_SRC="$FONT_DIR/$FONT_NAME"
FONT_DEST="/boot/grub/fonts/$FONT_NAME"


# ==========================================================
# Funções auxiliares
# ==========================================================

set_grub_option() {
    local key="$1"
    local value="$2"

    if grep -q "^${key}=" "$GRUB_DEFAULT"; then
        sudo sed -i "s|^${key}=.*|${key}=${value}|" "$GRUB_DEFAULT"
    elif grep -q "^#${key}=" "$GRUB_DEFAULT"; then
        sudo sed -i "s|^#${key}=.*|${key}=${value}|" "$GRUB_DEFAULT"
    else
        echo "${key}=${value}" | sudo tee -a "$GRUB_DEFAULT" > /dev/null
    fi
}


# ==========================================================
# 1. Verificações iniciais
# ==========================================================

echo "[1/7] Verificando arquivos do tema..."

if [ ! -f "$THEME_SRC/theme.txt" ]; then
    echo "Erro: theme/theme.txt não encontrado."
    exit 1
fi

if [ ! -f "$THEME_SRC/background.png" ]; then
    echo "Erro: theme/background.png não encontrado."
    exit 1
fi


# ==========================================================
# 2. Criar backup do GRUB
# ==========================================================

echo "[2/7] Criando backup de $GRUB_DEFAULT..."

if [ ! -f "$BACKUP" ]; then
    sudo cp "$GRUB_DEFAULT" "$BACKUP"
    echo "Backup criado em: $BACKUP"
else
    echo "Backup já existe. Não será sobrescrito."
fi


# ==========================================================
# 3. Converter fonte TTF para PF2, se necessário
# ==========================================================

echo "[3/7] Verificando fonte do tema..."

mkdir -p "$FONT_DIR"

if [ ! -f "$FONT_SRC" ]; then
    if [ -f "$FONT_TTF" ]; then
        echo "Convertendo fonte Baumans para o formato PF2..."
        grub-mkfont \
            -s 16 \
            -o "$FONT_SRC" \
            "$FONT_TTF"
    else
        echo "Aviso: fonte TTF não encontrada em:"
        echo "$FONT_TTF"
        echo "O tema será instalado, mas a fonte Baumans pode não funcionar."
    fi
else
    echo "Fonte PF2 já existe em: $FONT_SRC"
fi


# ==========================================================
# 4. Copiar tema para /boot/grub/themes
# ==========================================================

echo "[4/7] Copiando tema para $THEME_DEST..."

sudo mkdir -p /boot/grub/themes
sudo rm -rf "$THEME_DEST"
sudo cp -r "$THEME_SRC" "$THEME_DEST"


# ==========================================================
# 5. Copiar fonte para /boot/grub/fonts
# ==========================================================

echo "[5/7] Copiando fontes para /boot/grub/fonts..."

sudo mkdir -p /boot/grub/fonts

if [ -f "$FONT_SRC" ]; then
    sudo cp "$FONT_SRC" "$FONT_DEST"
    echo "Fonte copiada para: $FONT_DEST"
else
    echo "Aviso: nenhuma fonte PF2 foi copiada."
fi


# ==========================================================
# 6. Configurar /etc/default/grub
# ==========================================================

echo "[6/7] Configurando opções do GRUB..."

set_grub_option "GRUB_THEME" "\"$THEME_DEST/theme.txt\""
set_grub_option "GRUB_FONT" "\"$FONT_DEST\""

# Faz o GRUB lembrar a última opção inicializada
set_grub_option "GRUB_DEFAULT" "saved"
set_grub_option "GRUB_SAVEDEFAULT" "true"

# Mantém o menu visível
set_grub_option "GRUB_TIMEOUT_STYLE" "menu"
set_grub_option "GRUB_TIMEOUT" "5"


# ==========================================================
# 7. Gerar grub.cfg
# ==========================================================

echo "[7/7] Gerando configuração do GRUB..."

sudo grub-mkconfig -o "$GRUB_CFG"


# ==========================================================
# Finalização
# ==========================================================

echo
echo "Tema instalado com sucesso."
echo "Reinicie para testar."
echo
echo "Se algo ficar errado, entre no sistema e rode:"
echo "./uninstall.sh"
