#!/usr/bin/env bash
set -Eeuo pipefail

erro() { printf 'ERRO: %s\n' "$*" >&2; exit 1; }
aviso() { printf '\n%s\n' "$*"; }

[[ ${EUID:-$(id -u)} -eq 0 ]] || erro 'Execute este script como root no host Proxmox.'
command -v pct >/dev/null || erro 'O comando pct não foi encontrado. Execute no host Proxmox.'
command -v pveam >/dev/null || erro 'O comando pveam não foi encontrado.'

PACOTE=${1:-}
[[ -n "$PACOTE" && -f "$PACOTE" ]] || erro 'Uso: bash criar-lxc.sh /caminho/CaisControle-Proxmox.zip'
PACOTE=$(readlink -f -- "$PACOTE")
REPO=${2:-}
BRANCH=${3:-main}
[[ -z "$REPO" || "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || erro 'Repositório inválido; use OWNER/REPO.'
[[ "$BRANCH" =~ ^[A-Za-z0-9._-]+$ ]] || erro 'Nome de branch inválido.'
TMP_INSTALLER=$(mktemp /tmp/caiscontrole-in-container.XXXXXX)
trap 'rm -f -- "$TMP_INSTALLER"' EXIT
if [[ -n "$REPO" ]]; then
  curl --fail --silent --show-error --location "https://raw.githubusercontent.com/$REPO/$BRANCH/proxmox/instalar-no-container.sh" -o "$TMP_INSTALLER" || erro 'Não foi possível baixar o instalador interno atualizado do GitHub.'
  bash -n "$TMP_INSTALLER" || erro 'O instalador interno baixado contém erro de sintaxe.'
fi

read -r -p 'ID do container [215]: ' CTID
CTID=${CTID:-215}
[[ "$CTID" =~ ^[0-9]{3,6}$ ]] || erro 'O ID deve conter de 3 a 6 algarismos.'
pct status "$CTID" >/dev/null 2>&1 && erro "Já existe um container com ID $CTID."

read -r -p 'Hostname [caiscontrole]: ' HOSTNAME
HOSTNAME=${HOSTNAME:-caiscontrole}
[[ "$HOSTNAME" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}$ ]] || erro 'Hostname inválido.'
read -r -p 'Bridge de rede [vmbr0]: ' BRIDGE
BRIDGE=${BRIDGE:-vmbr0}
[[ "$BRIDGE" =~ ^[a-zA-Z0-9_.-]+$ ]] || erro 'Nome de bridge inválido.'
ip link show "$BRIDGE" >/dev/null 2>&1 || erro "A bridge $BRIDGE não existe neste nó."

read -r -p 'Armazenamento de rootdir [local-lvm]: ' ROOT_STORAGE
ROOT_STORAGE=${ROOT_STORAGE:-local-lvm}
pvesm status --storage "$ROOT_STORAGE" >/dev/null 2>&1 || erro "Armazenamento indisponível: $ROOT_STORAGE"
read -r -p 'Armazenamento de templates [local]: ' TEMPLATE_STORAGE
TEMPLATE_STORAGE=${TEMPLATE_STORAGE:-local}
pvesm status --storage "$TEMPLATE_STORAGE" >/dev/null 2>&1 || erro "Armazenamento indisponível: $TEMPLATE_STORAGE"

read -r -p 'IPv4 em CIDR (vazio usa DHCP; prefira reserva DHCP): ' ADDRESS
if [[ -n "$ADDRESS" ]]; then
  [[ "$ADDRESS" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}/[0-9]{1,2}$ ]] || erro 'Use o formato 192.168.1.50/24 ou deixe vazio para DHCP.'
  read -r -p 'Gateway IPv4: ' GATEWAY
  [[ "$GATEWAY" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || erro 'Informe um gateway IPv4 válido.'
  NET_CONFIG="name=eth0,bridge=$BRIDGE,ip=$ADDRESS,gw=$GATEWAY"
else
  NET_CONFIG="name=eth0,bridge=$BRIDGE,ip=dhcp"
fi

read -r -s -p 'Senha root temporária do container (Enter para usar chave SSH do host): ' ROOT_PASSWORD
printf '\n'
if [[ -z "$ROOT_PASSWORD" && ! -s /root/.ssh/authorized_keys ]]; then
  erro 'Não há chave em /root/.ssh/authorized_keys. Informe uma senha temporária.'
fi

UPDATE_MODE=manual
if [[ -n "$REPO" ]]; then
  read -r -p 'Atualizações: [M]anual ou [A]utomática? (M): ' UPDATE_CHOICE
  case "${UPDATE_CHOICE,,}" in
    a|auto|automatica|automática) UPDATE_MODE=automatic ;;
    ''|m|manual) UPDATE_MODE=manual ;;
    *) erro 'Escolha M para manual ou A para automática.' ;;
  esac
fi

TEMPLATE=$(pveam available --section system | awk '$2 ~ /^debian-13-standard_.*_amd64\.tar\.zst$/ {print $2}' | sort -V | tail -n 1)
[[ -n "$TEMPLATE" ]] || erro 'Não encontrei um template Debian 13 amd64. Confira a conectividade do Proxmox e os templates disponíveis.'
if ! pveam list "$TEMPLATE_STORAGE" | awk '{print $1}' | grep -Fxq "$TEMPLATE_STORAGE:vztmpl/$TEMPLATE"; then
  aviso "Baixando template $TEMPLATE..."
  pveam download "$TEMPLATE_STORAGE" "$TEMPLATE"
fi

CREATE_ARGS=(
  "$CTID" "$TEMPLATE_STORAGE:vztmpl/$TEMPLATE"
  --hostname "$HOSTNAME" --ostype debian --arch amd64
  --cores 1 --memory 1024 --swap 512
  --rootfs "$ROOT_STORAGE:8"
  --net0 "$NET_CONFIG"
  --unprivileged 1 --onboot 1
)
[[ -n "$ROOT_PASSWORD" ]] && CREATE_ARGS+=(--password "$ROOT_PASSWORD")
[[ -z "$ROOT_PASSWORD" ]] && CREATE_ARGS+=(--ssh-public-keys /root/.ssh/authorized_keys)

aviso "Criando LXC $CTID com 1 vCPU, 1 GiB RAM e disco root de 8 GiB..."
pct create "${CREATE_ARGS[@]}"
pct start "$CTID"

for _ in $(seq 1 60); do
  if pct exec "$CTID" -- sh -lc 'test -d /etc' >/dev/null 2>&1; then break; fi
  sleep 2
done
pct exec "$CTID" -- sh -lc 'test -d /etc' >/dev/null 2>&1 || erro 'O container não iniciou corretamente.'

aviso 'Instalando utilitários mínimos e copiando o pacote...'
pct exec "$CTID" -- apt-get update
pct exec "$CTID" -- apt-get install -y --no-install-recommends ca-certificates unzip curl xz-utils
pct push "$CTID" "$PACOTE" /root/CaisControle-Proxmox.zip
pct exec "$CTID" -- sh -lc 'mkdir -p /opt/caiscontrole-stage && unzip -oq /root/CaisControle-Proxmox.zip -d /opt/caiscontrole-stage'
if [[ -n "$REPO" ]]; then pct push "$CTID" "$TMP_INSTALLER" /opt/caiscontrole-stage/instalar-no-container.sh; fi
pct exec "$CTID" -- sh -lc "bash /opt/caiscontrole-stage/instalar-no-container.sh /opt/caiscontrole-stage '$REPO' '$UPDATE_MODE'"
pct exec "$CTID" -- rm -rf /opt/caiscontrole-stage /root/CaisControle-Proxmox.zip

IP=$(pct exec "$CTID" -- sh -lc "hostname -I | awk '{print \$1}'" | tr -d '\r')
aviso "Container criado. ID: $CTID | IP: ${IP:-verifique no Proxmox} | URL: https://${IP:-IP-DO-CONTAINER}:3010"
aviso 'Libere TCP 3010 na rede/firewall e crie uma reserva DHCP se o container usa DHCP.'
aviso "Credenciais iniciais: pct exec $CTID -- cat /root/caiscontrole-credenciais-iniciais.txt"
