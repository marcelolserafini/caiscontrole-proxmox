#!/usr/bin/env bash
set -Eeuo pipefail

erro() { printf 'ERRO: %s\n' "$*" >&2; exit 1; }
[[ ${EUID:-$(id -u)} -eq 0 ]] || erro 'Execute como root no host Proxmox.'
command -v curl >/dev/null || erro 'Instale curl no host Proxmox e tente novamente.'
command -v sha256sum >/dev/null || erro 'sha256sum não foi encontrado no host Proxmox.'

REPO=${1:-}
BRANCH=${2:-main}
[[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || erro 'Informe o repositório público no formato OWNER/REPO.'
[[ "$BRANCH" =~ ^[A-Za-z0-9._-]+$ ]] || erro 'Nome de branch inválido.'

TMP=$(mktemp -d /tmp/caiscontrole-proxmox.XXXXXX)
trap 'rm -rf -- "$TMP"' EXIT
BASE_RELEASE="https://github.com/$REPO/releases/latest/download"
BASE_RAW="https://raw.githubusercontent.com/$REPO/$BRANCH/proxmox"

printf 'Baixando instalador e pacote da release mais recente de %s...\n' "$REPO"
curl --fail --silent --show-error --location "$BASE_RELEASE/CaisControle-Proxmox.zip" -o "$TMP/CaisControle-Proxmox.zip"
curl --fail --silent --show-error --location "$BASE_RELEASE/CaisControle-Proxmox.zip.sha256" -o "$TMP/CaisControle-Proxmox.zip.sha256"
curl --fail --silent --show-error --location "$BASE_RAW/criar-lxc.sh" -o "$TMP/criar-lxc.sh"
grep -Eq '^[a-fA-F0-9]{64}  CaisControle-Proxmox\.zip$' "$TMP/CaisControle-Proxmox.zip.sha256" || erro 'Manifesto SHA-256 da release inválido.'
(cd "$TMP" && sha256sum --check --status CaisControle-Proxmox.zip.sha256) || erro 'O pacote baixado não passou na verificação SHA-256.'
chmod 0700 "$TMP/criar-lxc.sh"
bash "$TMP/criar-lxc.sh" "$TMP/CaisControle-Proxmox.zip" "$REPO" "$BRANCH"
