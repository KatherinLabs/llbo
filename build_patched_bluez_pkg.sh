#!/bin/bash
if [ "$EUID" -eq 0 ]; then
  echo "ATENÇÃO: Por favor, NÃO execute este script com sudo. O comando 'makepkg' do Arch deve ser rodado como usuário comum. O script solicitará a senha do sudo automaticamente quando necessário para a instalação."
  exit 1
fi

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
BUILD_DIR="/tmp/bluez-pkg-build"

echo "=== Preparando Build do BlueZ Customizado (CachyOS/Arch) ==="
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "Clonando o repositório oficial de empacotamento do BlueZ..."
git clone --depth=1 https://gitlab.archlinux.org/archlinux/packaging/packages/bluez.git "$BUILD_DIR"
if [ $? -ne 0 ]; then
  echo "Erro ao clonar o repositório do pacote."
  exit 1
fi

echo "Copiando o arquivo de patch..."
cp "$SCRIPT_DIR/gatt-client.patch" "$BUILD_DIR/"

echo "Modificando o PKGBUILD do BlueZ..."
python3 - <<'EOF' "$BUILD_DIR/PKGBUILD"
import sys

pkgbuild_path = sys.argv[1]
with open(pkgbuild_path, 'r') as f:
    lines = f.readlines()

out = []
in_source = False
in_sha = False

for line in lines:
    if 'source=(' in line:
        in_source = True
    if 'sha256sums=(' in line:
        in_sha = True
        
    if in_source and ')' in line:
        line = line.replace(')', '\n        gatt-client.patch)')
        in_source = False
        
    if in_sha and ')' in line:
        line = line.replace(')', '\n            \'SKIP\')')
        in_sha = False
        
    if 'prepare() {' in line:
        line = line + '\n  patch -Np1 -d "${pkgbase}-${pkgver}" -i "${srcdir}/gatt-client.patch"\n'
        
    out.append(line)

with open(pkgbuild_path, 'w') as f:
    f.writelines(out)
print("PKGBUILD modificado com sucesso!")
EOF

if [ $? -ne 0 ]; then
  echo "Erro ao modificar o PKGBUILD!"
  exit 1
fi

echo "Iniciando compilação e instalação do pacote (makepkg)..."
cd "$BUILD_DIR"
# makepkg -s (instala dependências) -i (instala pacote no final)
makepkg -si --noconfirm --skippgpcheck
if [ $? -ne 0 ]; then
  echo "Erro na compilação ou instalação do pacote!"
  exit 1
fi

echo ""
echo "=========================================================="
echo "Sucesso! O pacote bluez customizado foi compilado e instalado."
echo "Ele foi compilado usando as otimizações do seu sistema (CachyOS/Zen)."
echo ""
echo "IMPORTANTE: Para evitar que futuras atualizações do sistema"
echo "sobrescrevam este pacote, você deve adicionar o 'bluez' ao IgnorePkg"
echo "no arquivo /etc/pacman.conf:"
echo "  IgnorePkg = bluez bluez-libs bluez-utils obexd"
echo ""
echo "Reiniciando o serviço de bluetooth para aplicar..."
sudo systemctl restart bluetooth
echo "Pronto! Teclado Weibo ativado com o BlueZ oficial compilado da distro!"
echo "=========================================================="
