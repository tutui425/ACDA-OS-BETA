#!/bin/sh
# ACDA OS - script de construcao da ISO
# Uso: sudo ./construir.sh        (se "Permission denied": sudo sh construir.sh)
set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "Rode como administrador: sudo sh construir.sh"
    exit 1
fi

cd "$(dirname "$0")"

# ---------- caminho com espacos/parenteses: o live-build recusa, entao copiamos para um lugar seguro ----------
case "$(pwd)" in
    *[!A-Za-z0-9._/-]*)
        ORIGEM="$(pwd)"
        DONO="${SUDO_USER:-root}"
        DONO_HOME="$(getent passwd "$DONO" | cut -d: -f6)"
        [ -n "$DONO_HOME" ] || DONO_HOME="/root"
        DESTINO="$DONO_HOME/acda-os-build"
        if [ -e "$DESTINO" ] && [ ! -f "$DESTINO/auto/config" ]; then
            DESTINO="$DONO_HOME/acda-os-build-$(date +%H%M%S)"
        fi
        echo "AVISO: a pasta atual tem espacos ou caracteres especiais no caminho:"
        echo "       $ORIGEM"
        echo "       O live-build nao funciona assim. Copiando o projeto para:"
        echo "       $DESTINO"
        rm -rf "$DESTINO"
        cp -a "$ORIGEM" "$DESTINO"
        chown -R "$DONO:$(id -gn "$DONO" 2>/dev/null || echo "$DONO")" "$DESTINO" 2>/dev/null || true
        cd "$DESTINO"
        ;;
esac

# ---------- verificacoes antes de comecar ----------
case "$(pwd)" in
    /mnt/*)
        echo "ERRO: esta pasta esta no disco do Windows (/mnt/...)."
        echo "Copie a pasta acda-os para dentro do Linux (por exemplo ~/acda-os) e rode de la."
        exit 1
        ;;
esac

if [ "$(uname -m)" != "x86_64" ]; then
    echo "ERRO: este script precisa rodar em um Linux de 64 bits (x86_64). Encontrado: $(uname -m)"
    exit 1
fi

if [ ! -r /etc/os-release ] || ! grep -qi 'debian' /etc/os-release; then
    echo "ERRO: use um Debian (12 ou 13) para construir a ISO."
    echo "O live-build do Ubuntu e uma versao antiga e diferente, que nao funciona com este projeto."
    echo "Opcoes: maquina virtual com Debian, ou no Windows: wsl --install -d Debian"
    exit 1
fi
if grep -qi '^ID=ubuntu' /etc/os-release; then
    echo "ERRO: Ubuntu detectado. Use Debian (veja o LEIAME.md)."
    exit 1
fi

LIVRE_KB=$(df -Pk . | awk 'NR==2{print $4}')
if [ "${LIVRE_KB:-0}" -lt 15000000 ]; then
    echo "ERRO: pouco espaco livre aqui ($((LIVRE_KB / 1024)) MB). Sao necessarios pelo menos 15 GB."
    exit 1
fi

# ---------- arquivos vindos do Windows: corrige finais de linha e permissoes ----------
echo "==> Ajustando finais de linha e permissoes dos scripts..."
for f in construir.sh auto/config config/hooks/normal/* config/includes.chroot/usr/local/bin/*; do
    [ -f "$f" ] || continue
    sed -i 's/\r$//' "$f"
    chmod +x "$f"
done

# ---------- ferramentas ----------
echo "==> Instalando ferramentas de construcao..."
apt-get update
apt-get install -y live-build debootstrap debian-archive-keyring squashfs-tools xorriso \
    mtools dosfstools isolinux syslinux syslinux-common grub-pc-bin grub-efi-amd64-bin zstd zsync curl

# Debian 12 antigo pode nao conhecer o "trixie" no debootstrap
if [ ! -e /usr/share/debootstrap/scripts/trixie ]; then
    ln -s sid /usr/share/debootstrap/scripts/trixie
fi

echo "==> Verificando acesso aos repositorios do Debian..."
if ! curl -fsI --max-time 20 http://deb.debian.org/debian/dists/trixie/Release >/dev/null; then
    echo "ERRO: nao consegui acessar http://deb.debian.org (sem internet, proxy ou firewall?)."
    exit 1
fi

# ---------- construcao ----------
echo "==> Limpando construcoes anteriores..."
lb clean --purge || true

echo "==> Gerando configuracao (auto/config)..."
lb config

echo "==> Aplicando splash do ACDA OS nos menus de boot da ISO..."
if [ ! -d config/bootloaders ]; then
    cp -r /usr/share/live/build/bootloaders config/bootloaders
fi
find config/bootloaders -name 'splash.png' -exec cp config/bootloaders-splash/splash.png {} \;

echo "==> Construindo a ISO (30 a 90 minutos, precisa de internet)..."
lb build 2>&1 | tee build.log

echo
if ls ./*.iso >/dev/null 2>&1; then
    echo "==> Pronto! ISO gerada em: $(pwd)"
    ls -lh ./*.iso
else
    echo "ERRO: a ISO nao foi gerada. Veja as ultimas linhas do build.log:"
    tail -n 40 build.log
    exit 1
fi
