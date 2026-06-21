#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Por favor, execute este script com sudo: sudo bash $0"
  exit 1
fi

HOOKS_DIR="/etc/pacman.d/hooks"
HOOK_FILE="$HOOKS_DIR/patch-bluez.hook"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Criando diretório de hooks se não existir..."
mkdir -p "$HOOKS_DIR"

echo "Criando arquivo de hook em $HOOK_FILE..."
cat <<EOF > "$HOOK_FILE"
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = bluez

[Action]
Description = Disparando recompilação automática do BlueZ customizado (Teclado Weibo)...
When = PostTransaction
Depends = git
Depends = python
Depends = base-devel
Exec = /usr/bin/bash -c "nohup $SCRIPT_DIR/build_after_lock.sh >/dev/null 2>&1 &"
EOF

echo "=========================================================="
echo "Hook do pacman instalado com sucesso!"
echo "Agora, sempre que o 'bluez' for atualizado ou instalado,"
echo "o sistema compilará e reinstalará automaticamente a versão"
echo "customizada com o patch em segundo plano."
echo ""
echo "Você pode acompanhar o progresso das compilações automáticas em:"
echo "tail -f /tmp/patch-bluez-hook.log"
echo "=========================================================="
