#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

UPDATES_DIR="/lib/modules/$(uname -r)/updates"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Descarregando drivers atuais da memória..."
rmmod btusb 2>/dev/null
rmmod btmtk 2>/dev/null

mkdir -p "$UPDATES_DIR"

# Verificar se existem backups renomeados na pasta updates, ou se precisamos copiar da pasta local
if [ -f "$UPDATES_DIR/btmtk.ko.patched" ]; then
  mv -v "$UPDATES_DIR/btmtk.ko.patched" "$UPDATES_DIR/btmtk.ko"
elif [ -f "$SCRIPT_DIR/btmtk.ko" ]; then
  cp -v "$SCRIPT_DIR/btmtk.ko" "$UPDATES_DIR/btmtk.ko"
fi

if [ -f "$UPDATES_DIR/btusb.ko.patched" ]; then
  mv -v "$UPDATES_DIR/btusb.ko.patched" "$UPDATES_DIR/btusb.ko"
elif [ -f "$SCRIPT_DIR/btusb.ko" ]; then
  cp -v "$SCRIPT_DIR/btusb.ko" "$UPDATES_DIR/btusb.ko"
fi

echo "Atualizando dependências de módulos do kernel..."
depmod -a

echo "Carregando drivers modificados (patched)..."
modprobe btusb
if [ $? -eq 0 ]; then
  echo "Drivers modificados com o patch carregados com sucesso!"
else
  echo "Erro ao carregar drivers modificados."
  exit 1
fi

lsmod | grep -E "btusb|btmtk"
