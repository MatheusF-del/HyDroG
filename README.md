# HyDroG

HyDroG é um tema customizado para o GRUB desenvolvido para Arch Linux, com visual inspirado em uma interface moderna feita no Figma.

## Estrutura

- `theme/`: arquivos do tema do GRUB
- `install.sh`: script de instalação
- `uninstall.sh`: script para remover/restaurar configuração
- `theme/theme.txt`: arquivo principal do tema

## Instalação

```bash
chmod +x install.sh uninstall.sh
./install.sh

## Remoção
./uninstall.sh

Observação

Este tema não modifica diretamente o arquivo /boot/grub/grub.cfg.
Ele altera /etc/default/grub, copia o tema para /boot/grub/themes/HyDroG e gera novamente a configuração do GRUB.

