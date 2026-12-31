#!/usr/bin/env bash
set -Eeuo pipefail

APP_ROOT=/opt/caiscontrole
DATA_DIR=/var/lib/caiscontrole
SERVICE=caiscontrole.service
ENV_FILE=/etc/caiscontrole/caiscontrole.env
PORT=3010
TMP=$(mktemp -d /var/tmp/caiscontrole-update.XXXXXX)
LOCK=/run/lock/caiscontrole-update.lock
OLD_TARGET=''
NEW_DIR=''
SERVICE_STOPPED=0

log() { printf '%s %s\n' "$(date --iso-8601=seconds)" "$*"; }
cleanup() { rm -rf -- "$TMP"; }
rollback() {
  local reason=$1
  log "Falha na atualização: $reason"
  if [[ -n "$OLD_TARGET" && -n "$NEW_DIR" && -L "$APP_ROOT/current" ]]; then
    systemctl stop "$SERVICE" || true
    ln -sfn "$OLD_TARGET" "$APP_ROOT/current"
    systemctl start "$SERVICE" || true
  elif (( SERVICE_STOPPED )); then
    systemctl start "$SERVICE" || true
  fi
  exit 1
}
trap cleanup EXIT

[[ ${EUID:-$(id -u)} -eq 0 ]] || { log 'Execute como root.'; exit 1; }
exec 9>"$LOCK"
flock -n 9 || { log 'Outra atualização já está em andamento.'; exit 0; }
[[ -f "$ENV_FILE" && -L "$APP_ROOT/current" ]] || { log 'Instalação Proxmox com atualizações não configurada.'; exit 1; }
REPO=$(sed -nE 's/^GITHUB_REPO=([A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+)$/\1/p' "$ENV_FILE" | head -n 1)
[[ -n "$REPO" ]] || { log 'GITHUB_REPO ausente em /etc/caiscontrole/caiscontrole.env.'; exit 1; }

BASE="https://github.com/$REPO/releases/latest/download"
curl --fail --silent --show-error --location "$BASE/CaisControle-Proxmox.zip" -o "$TMP/CaisControle-Proxmox.zip" || { log 'Não foi possível baixar a última release.'; exit 1; }
curl --fail --silent --show-error --location "$BASE/CaisControle-Proxmox.zip.sha256" -o "$TMP/CaisControle-Proxmox.zip.sha256" || { log 'Não foi possível baixar o SHA-256.'; exit 1; }
grep -Eq '^[a-fA-F0-9]{64}  CaisControle-Proxmox\.zip$' "$TMP/CaisControle-Proxmox.zip.sha256" || { log 'Manifesto SHA-256 inválido.'; exit 1; }
(cd "$TMP" && sha256sum --check --status CaisControle-Proxmox.zip.sha256) || { log 'O pacote não passou na verificação SHA-256.'; exit 1; }

mkdir -p "$APP_ROOT/releases"
unzip -q "$TMP/CaisControle-Proxmox.zip" 'app/*' -d "$TMP/unpacked" || { log 'Não foi possível extrair o pacote.'; exit 1; }
[[ -f "$TMP/unpacked/app/package.json" && -f "$TMP/unpacked/app/package-lock.json" ]] || { log 'Pacote sem os arquivos de aplicação necessários.'; exit 1; }
VERSION=$(/usr/local/bin/node -p "require('$TMP/unpacked/app/package.json').version")
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][A-Za-z0-9.-]+)?$ ]] || { log 'Versão inválida no pacote.'; exit 1; }
CURRENT_VERSION=$(/usr/local/bin/node -p "require('$APP_ROOT/current/package.json').version")
if [[ "$VERSION" == "$CURRENT_VERSION" ]]; then log "Já está na versão $VERSION."; exit 0; fi

NEW_DIR="$APP_ROOT/releases/$VERSION"
[[ ! -e "$NEW_DIR" ]] || { log "A pasta da versão $VERSION já existe; verificando a instalação atual."; exit 1; }
install -d -o root -g root -m 0755 "$NEW_DIR"
cp -a "$TMP/unpacked/app/." "$NEW_DIR/"
chown -R root:root "$NEW_DIR"
(cd "$NEW_DIR" && npm ci --omit=dev --no-audit --no-fund) || { rm -rf -- "$NEW_DIR"; log 'A instalação das dependências falhou; o serviço atual segue ativo.'; exit 1; }

ACTIVE=$(/usr/local/bin/node - "$DATA_DIR/embarque.db" <<'NODE'
const Database = require('/opt/caiscontrole/current/node_modules/better-sqlite3');
const db = new Database(process.argv[2], { readonly: true, fileMustExist: true });
const row = db.prepare("SELECT count(*) AS n FROM viagens WHERE status IN ('aberto', 'em_passeio')").get();
db.close();
process.stdout.write(String(row.n));
NODE
) || { rm -rf -- "$NEW_DIR"; log 'Não foi possível verificar o estado das viagens.'; exit 1; }
if [[ "$ACTIVE" != 0 ]]; then rm -rf -- "$NEW_DIR"; log "Atualização adiada: há $ACTIVE viagem(ns) em andamento."; exit 0; fi

OLD_TARGET=$(readlink -f "$APP_ROOT/current")
systemctl stop "$SERVICE" || { rm -rf -- "$NEW_DIR"; log 'Não foi possível parar o serviço; release atual preservada.'; exit 1; }
SERVICE_STOPPED=1
ACTIVE=$(/usr/local/bin/node - "$DATA_DIR/embarque.db" <<'NODE'
const Database = require('/opt/caiscontrole/current/node_modules/better-sqlite3');
const db = new Database(process.argv[2], { readonly: true, fileMustExist: true });
const row = db.prepare("SELECT count(*) AS n FROM viagens WHERE status IN ('aberto', 'em_passeio')").get();
db.close();
process.stdout.write(String(row.n));
NODE
) || rollback 'não foi possível conferir as viagens com o serviço parado'
if [[ "$ACTIVE" != 0 ]]; then systemctl start "$SERVICE"; SERVICE_STOPPED=0; rm -rf -- "$NEW_DIR"; log "Atualização adiada: surgiram $ACTIVE viagem(ns) em andamento."; exit 0; fi

/usr/local/bin/node "$OLD_TARGET/scripts/banco.js" backup --json --root "$DATA_DIR" >/dev/null 2>&1 || rollback 'backup do banco falhou'
ln -sfn "$NEW_DIR" "$APP_ROOT/current"
systemctl start "$SERVICE" || rollback 'o serviço novo não iniciou'
SERVICE_STOPPED=0
for _ in $(seq 1 30); do
  if curl --insecure --fail --silent https://127.0.0.1:$PORT/healthz >/dev/null; then
    log "Atualização concluída: $CURRENT_VERSION → $VERSION. Backup salvo em $DATA_DIR/backups."
    exit 0
  fi
  sleep 1
done
rollback 'a verificação de saúde falhou; retornando à versão anterior'
