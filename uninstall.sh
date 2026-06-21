#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

echo "Removendo drivers do DKMS..."
dkms remove -m btusb-mt7925-patched -v 1.0 --all

echo "Removendo fontes de /usr/src..."
rm -rf /usr/src/btusb-mt7925-patched-1.0

echo "Atualizando dependências de módulos..."
depmod -a

echo "=========================================="
echo "Desinstalação do DKMS concluída!"
echo "Para voltar a usar os drivers padrão do sistema agora, reinicie o computador ou rode:"
echo "sudo rmmod btusb btmtk && sudo modprobe btusb"
echo "=========================================="
