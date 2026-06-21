#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

echo "Parando o serviço bluetooth oficial do sistema..."
systemctl stop bluetooth

echo "Rodando o bluetoothd customizado compilado com o patch..."
echo "Aperte Ctrl+C para encerrar o teste."
echo "--------------------------------------------------------"

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
"$PARENT_DIR/bluez_build/bluez-5.86/src/bluetoothd" -n -d

echo "--------------------------------------------------------"
echo "Restaurando o serviço bluetooth oficial do sistema..."
systemctl start bluetooth
echo "Serviço original restaurado!"
