# CaisControle no Proxmox (LXC Debian)

Instalador automatizado para criar um container Debian no Proxmox, configurar o CaisControle como serviço e habilitar atualizações diárias com backup e rollback.

## Instalação com um comando

No shell do nó Proxmox, como `root`, execute:

```bash
curl -fsSL https://raw.githubusercontent.com/marcelolserafini/caiscontrole-proxmox/main/proxmox/instalar-proxmox.sh | bash -s -- marcelolserafini/caiscontrole-proxmox
```

O instalador baixa o pacote da última Release, verifica o SHA-256 e pergunta o ID, armazenamento, bridge e endereço de rede.

## Guia completo

Consulte [proxmox/LEIA-ME.md](proxmox/LEIA-ME.md) para os requisitos, operação, backups e atualizações.
