#!/bin/bash

# Este script aguarda a liberação do lock do pacman e inicia a compilação em segundo plano.
LOCK_FILE="/var/lib/pacman/db.lck"
USER_NAME=$(stat -c '%U' "$0")
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Aguardando o pacman encerrar..." >> /tmp/patch-bluez-hook.log

# Esperar até que o arquivo de lock suma (máximo 60 segundos para segurança)
count=0
while [ -f "$LOCK_FILE" ]; do
  sleep 1
  count=$((count + 1))
  if [ $count -gt 60 ]; then
    echo "Timeout aguardando o lock do pacman ser liberado." >> /tmp/patch-bluez-hook.log
    exit 1
  fi
done

echo "Lock liberado. Iniciando build do BlueZ como usuário $USER_NAME..." >> /tmp/patch-bluez-hook.log

# Rodar o script de compilação como o usuário comum
sudo -u "$USER_NAME" "$SCRIPT_DIR/build_patched_bluez_pkg.sh" >> /tmp/patch-bluez-hook.log 2>&1

echo "Build e instalação automáticos concluídos!" >> /tmp/patch-bluez-hook.log
