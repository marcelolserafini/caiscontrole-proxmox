#!/usr/bin/env bash
set -Eeuo pipefail

erro() { printf 'ERRO: %s\n' "$*" >&2; exit 1; }
[[ ${EUID:-$(id -u)} -eq 0 ]] || erro 'Execute como root dentro do container.'
ORIGEM=${1:-/opt/caiscontrole-stage}
ORIGEM=$(readlink -f -- "$ORIGEM")
[[ -f "$ORIGEM/app/package.json" && -f "$ORIGEM/app/package-lock.json" ]] || erro "Pacote inválido: $ORIGEM/app não contém package.json e package-lock.json."
GITHUB_REPO=${2:-}
UPDATE_MODE=${3:-manual}
[[ -z "$GITHUB_REPO" || "$GITHUB_REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || erro 'Repositório inválido; use OWNER/REPO.'
[[ "$UPDATE_MODE" == manual || "$UPDATE_MODE" == automatic ]] || erro 'Modo inválido; use manual ou automatic.'

APP_ROOT=/opt/caiscontrole
VERSION=$(node -p "require('$ORIGEM/app/package.json').version")
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$ ]] || erro 'Versão inválida no package.json.'
APP_DIR=$APP_ROOT/releases/$VERSION
CURRENT=$APP_ROOT/current
DATA_DIR=/var/lib/caiscontrole
SERVICE_USER=caiscontrole
NODE_VERSION=24

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl xz-utils python3 make g++

ARCH=$(dpkg --print-architecture)
case "$ARCH" in
  amd64) NODE_ARCH=x64 ;;
  arm64) NODE_ARCH=arm64 ;;
  *) erro "Arquitetura não suportada pelo instalador: $ARCH" ;;
esac

SHASUMS=$(mktemp)
trap 'rm -f "$SHASUMS"' EXIT
curl --fail --silent --show-error --location "https://nodejs.org/dist/latest-v${NODE_VERSION}.x/SHASUMS256.txt" -o "$SHASUMS"
NODE_ARCHIVE=$(awk -v arch="$NODE_ARCH" '$2 ~ "^node-v" && $2 ~ ("-linux-" arch "[.]tar[.]xz$") {print $2; exit}' "$SHASUMS")
[[ -n "$NODE_ARCHIVE" ]] || erro 'Não foi possível encontrar o pacote Node.js LTS para esta arquitetura.'
NODE_HASH=$(awk -v archive="$NODE_ARCHIVE" '$2 == archive {print $1}' "$SHASUMS")
[[ "$NODE_HASH" =~ ^[a-f0-9]{64}$ ]] || erro 'Checksum do Node.js inválido ou ausente.'

TMP_NODE=$(mktemp -d)
curl --fail --silent --show-error --location "https://nodejs.org/dist/latest-v${NODE_VERSION}.x/$NODE_ARCHIVE" -o "$TMP_NODE/$NODE_ARCHIVE"
printf '%s  %s\n' "$NODE_HASH" "$TMP_NODE/$NODE_ARCHIVE" | sha256sum --check --status || erro 'A verificação SHA-256 do Node.js falhou.'
mkdir -p /usr/local/lib/nodejs
tar -xJf "$TMP_NODE/$NODE_ARCHIVE" -C /usr/local/lib/nodejs
NODE_HOME="/usr/local/lib/nodejs/${NODE_ARCHIVE%.tar.xz}"
ln -sfn "$NODE_HOME/bin/node" /usr/local/bin/node
ln -sfn "$NODE_HOME/bin/npm" /usr/local/bin/npm
ln -sfn "$NODE_HOME/bin/npx" /usr/local/bin/npx
rm -rf "$TMP_NODE"
trap - EXIT

id "$SERVICE_USER" >/dev/null 2>&1 || useradd --system --home-dir "$DATA_DIR" --create-home --shell /usr/sbin/nologin "$SERVICE_USER"
install -d -o root -g root -m 0755 "$APP_ROOT"
install -d -o root -g root -m 0755 "$APP_ROOT/releases"
install -d -o "$SERVICE_USER" -g "$SERVICE_USER" -m 0750 "$DATA_DIR"
if [[ -e "$DATA_DIR/embarque.db" || -e "$CURRENT" || -e "$APP_DIR" ]]; then
  erro "Já há uma instalação ou banco em $APP_ROOT ou $DATA_DIR. Este instalador não substitui dados existentes."
fi
install -d -o root -g root -m 0755 "$APP_DIR"
cp -a "$ORIGEM/app/." "$APP_DIR/"
chown -R root:root "$APP_DIR"
ln -s "$APP_DIR" "$CURRENT"
cd "$APP_DIR"
npm ci --omit=dev --no-audit --no-fund

cat >/etc/systemd/system/caiscontrole.service <<'UNIT'
[Unit]
Description=CaisControle - Sistema de embarque de passageiros
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=caiscontrole
Group=caiscontrole
WorkingDirectory=/opt/caiscontrole/current
Environment=NODE_ENV=production
Environment=CAISCONTROLE_HOME=/var/lib/caiscontrole
Environment=PORT=3010
EnvironmentFile=-/etc/caiscontrole/caiscontrole.env
ExecStart=/usr/local/bin/node /opt/caiscontrole/current/server.js
Restart=on-failure
RestartSec=3
TimeoutStopSec=30
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=/var/lib/caiscontrole

[Install]
WantedBy=multi-user.target
UNIT

install -d -o root -g root -m 0755 /etc/caiscontrole
{
  printf '# Opcional: PUBLIC_URL=https://embarque.exemplo.com\n'
  [[ -z "$GITHUB_REPO" ]] || printf 'GITHUB_REPO=%s\n' "$GITHUB_REPO"
} >/etc/caiscontrole/caiscontrole.env
chmod 0640 /etc/caiscontrole/caiscontrole.env
if [[ -f "$ORIGEM/atualizar-lxc.sh" ]]; then
  install -o root -g root -m 0750 "$ORIGEM/atualizar-lxc.sh" /usr/local/sbin/caiscontrole-update
fi

if [[ -n "$GITHUB_REPO" ]]; then
  cat >/etc/systemd/system/caiscontrole-update.service <<'UNIT'
[Unit]
Description=Verificar e aplicar atualização do CaisControle
After=network-online.target caiscontrole.service
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/caiscontrole-update
UNIT
  cat >/etc/systemd/system/caiscontrole-update.timer <<'UNIT'
[Unit]
Description=Verificação diária de atualização do CaisControle

[Timer]
OnCalendar=*-*-* 04:17:00
Persistent=true
RandomizedDelaySec=20m
Unit=caiscontrole-update.service

[Install]
WantedBy=timers.target
UNIT
fi

SETUP_JSON=$(runuser -u "$SERVICE_USER" -- env CAISCONTROLE_HOME="$DATA_DIR" PORT=3010 node "$APP_DIR/scripts/instalacao.js" preparar)
printf '%s\n' "$SETUP_JSON" | node -e "let s='';process.stdin.on('data',c=>s+=c).on('end',()=>{const d=JSON.parse(s);if(d.criado)console.log('Login: '+d.login+'\\nSenha: '+d.senha);else console.log('Administrador existente: dados preservados.');});" >/root/caiscontrole-credenciais-iniciais.txt
chmod 0600 /root/caiscontrole-credenciais-iniciais.txt

systemctl daemon-reload
systemctl enable --now caiscontrole.service
if [[ -n "$GITHUB_REPO" && "$UPDATE_MODE" == automatic ]]; then systemctl enable --now caiscontrole-update.timer; fi
for _ in $(seq 1 30); do
  if curl --insecure --fail --silent https://127.0.0.1:3010/healthz >/dev/null; then break; fi
  sleep 1
done
curl --insecure --fail --silent https://127.0.0.1:3010/healthz >/dev/null || {
  systemctl --no-pager --full status caiscontrole.service || true
  erro 'O serviço não respondeu em https://127.0.0.1:3010/healthz.'
}

printf '\nCaisControle instalado e ativo.\n'
printf 'Estado: systemctl status caiscontrole\n'
printf 'Logs: journalctl -u caiscontrole -f\n'
if [[ -n "$GITHUB_REPO" ]]; then
  printf 'Modo de atualização: %s\n' "$UPDATE_MODE"
  printf 'Atualizar agora: systemctl start caiscontrole-update.service\n'
  printf 'Trocar o modo: systemctl enable --now caiscontrole-update.timer (automática) ou systemctl disable --now caiscontrole-update.timer (manual)\n'
fi
printf 'Credenciais iniciais (root): /root/caiscontrole-credenciais-iniciais.txt\n'
