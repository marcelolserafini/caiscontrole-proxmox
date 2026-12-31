# CaisControle no Proxmox (LXC Debian)

Guia e instalador para executar o CaisControle em um container Debian no Proxmox.

O assistente de criação permite escolher atualizações manuais ou automáticas. O padrão é manual. Para um container já instalado, consulte [proxmox/LEIA-ME.md](proxmox/LEIA-ME.md#operacao).

## Instalação

No shell do Proxmox, substitua `OWNER/REPO` pelo repositório:

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/REPO/main/proxmox/instalar-proxmox.sh | bash -s -- OWNER/REPO
```

O repositório precisa ter uma Release com `CaisControle-Proxmox.zip` e `CaisControle-Proxmox.zip.sha256`.
