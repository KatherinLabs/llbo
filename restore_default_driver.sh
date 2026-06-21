#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

UPDATES_DIR="/lib/modules/$(uname -r)/updates"

echo "Descarregando drivers modificados da memória..."
rmmod btusb 2>/dev/null
rmmod btmtk 2>/dev/null

if [ -d "$UPDATES_DIR" ]; then
  echo "Removendo drivers personalizados da pasta de atualizações permanentes..."
  if [ -f "$UPDATES_DIR/btmtk.ko" ]; then
    mv -v "$UPDATES_DIR/btmtk.ko" "$UPDATES_DIR/btmtk.ko.patched"
  fi
  if [ -f "$UPDATES_DIR/btusb.ko" ]; then
    mv -v "$UPDATES_DIR/btusb.ko" "$UPDATES_DIR/btusb.ko.patched"
  fi
fi

echo "Atualizando dependências de módulos do kernel..."
depmod -a

echo "Carregando drivers oficiais do sistema..."
modprobe btusb
if [ $? -eq 0 ]; then
  echo "Drivers originais da distribuição carregados com sucesso!"
else
  echo "Erro ao carregar drivers oficiais."
  exit 1
fi

lsmod | grep -E "btusb|btmtk"
