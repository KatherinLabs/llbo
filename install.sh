#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

# Verificar se dkms está instalado
if ! command -v dkms &> /dev/null; then
  echo "Erro: dkms não está instalado."
  echo "Instale-o usando o gerenciador de pacotes da sua distribuição:"
  echo "  - openSUSE: sudo zypper in dkms"
  echo "  - Arch Linux: sudo pacman -S dkms"
  echo "  - Ubuntu/Debian: sudo apt install dkms"
  echo "  - Fedora: sudo dnf install dkms"
  exit 1
fi

SRC_DIR="/usr/src/btusb-mt7925-patched-1.0"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Preparando diretório de fontes em $SRC_DIR..."
# Remover instalação antiga se houver
if [ -d "$SRC_DIR" ]; then
  echo "Removendo instalação antiga do DKMS..."
  dkms remove -m btusb-mt7925-patched -v 1.0 --all &>/dev/null
  rm -rf "$SRC_DIR"
fi

# Criar e copiar fontes
mkdir -p "$SRC_DIR"
cp "$SCRIPT_DIR"/btusb.c "$SRC_DIR"/
cp "$SCRIPT_DIR"/btmtk.c "$SRC_DIR"/
cp "$SCRIPT_DIR"/btmtk.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btintel.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btbcm.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btrtl.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/Makefile "$SRC_DIR"/
cp "$SCRIPT_DIR"/dkms.conf "$SRC_DIR"/

echo "Registrando módulo no DKMS..."
dkms add -m btusb-mt7925-patched -v 1.0

echo "Compilando módulo com DKMS..."
dkms build -m btusb-mt7925-patched -v 1.0
if [ $? -ne 0 ]; then
  echo "Erro ao compilar o módulo!"
  exit 1
fi

echo "Instalando módulo no sistema..."
dkms install -m btusb-mt7925-patched -v 1.0
if [ $? -ne 0 ]; then
  echo "Erro ao instalar o módulo!"
  exit 1
fi

echo "Atualizando dependências dos módulos..."
depmod -a

echo "=========================================="
echo "Instalação concluída com sucesso com o DKMS!"
echo "O driver modificado será recompilado automaticamente a cada atualização de kernel."
echo ""
echo "Para carregar o novo driver agora, reinicie o computador ou rode:"
echo "sudo rmmod btusb btmtk && sudo modprobe btusb"
echo "=========================================="
