# CaisControle no Proxmox (LXC Debian)

O instalador cria um container Debian 13 sem privilégios e instala o servidor Node.js como serviço `systemd`. O launcher Windows não é usado. O pacote é montado no computador do projeto e enviado ao nó Proxmox; nenhum banco, usuário, certificado privado ou backup local entra no pacote.

## Publicação no GitHub e instalação com um comando

Gere uma pasta somente com os arquivos destinados ao GitHub:

```powershell
.\proxmox\preparar-publicacao.ps1
```

Publique o conteúdo de `CaisControle-Proxmox-GitHub` em um repositório GitHub. O repositório usado pelo comando abaixo precisa ser **público**, e uma Release precisa conter `CaisControle-Proxmox.zip` e `CaisControle-Proxmox.zip.sha256`. O arquivo `proxmox/criar-lxc.sh` deve estar na branch informada (por padrão, `main`). Não publique a pasta completa deste projeto: ela contém dados locais e chaves privadas.

No shell do Proxmox, execute (substitua `OWNER/REPO`):

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/REPO/main/proxmox/instalar-proxmox.sh | bash -s -- OWNER/REPO
```

O bootstrap baixa os scripts e o ZIP da última Release, confere o SHA-256 e abre as perguntas de criação do LXC, incluindo a escolha entre atualização manual e automática (o padrão é manual). Para selecionar outra branch, passe um segundo argumento depois do repositório.

## Requisitos sugeridos

- Proxmox VE com template `debian-13-standard` amd64 disponível.
- Bridge conectada à rede dos aparelhos, normalmente `vmbr0`.
- Armazenamento com `rootdir` (o padrão do script é `local-lvm`) e armazenamento de template (padrão `local`).
- 1 vCPU, 1 GiB de memória, 512 MiB de swap e disco de 8 GiB. Para uso maior, ajuste os recursos depois no Proxmox.
- Rede com reserva DHCP ou IPv4 estático para manter o endereço do QR Code.

## Instalação

1. No Windows, abra PowerShell na pasta do projeto e gere o pacote limpo:

   ```powershell
   .\proxmox\empacotar.ps1
   ```

2. Copie `CaisControle-Proxmox.zip` e `proxmox/criar-lxc.sh` para o nó Proxmox. Por exemplo, execute `scp` do computador de desenvolvimento para `/root/` no nó.

3. No shell do Proxmox, execute:

   ```bash
   bash /root/criar-lxc.sh /root/CaisControle-Proxmox.zip
   ```

   O script pergunta o ID, hostname, bridge, storages, rede e senha root temporária. Se o ID já existir, ele para sem alterar o container. Para evitar mudança de endereço, use DHCP com reserva no roteador ou informe IP/gateway estáticos.

4. Leia a senha inicial no console do Proxmox:

   ```bash
   pct exec ID -- cat /root/caiscontrole-credenciais-iniciais.txt
   ```

   Troque essa senha depois do primeiro login. Remova o arquivo após guardá-la em local seguro.

5. Acesse `https://IP-DO-CONTAINER:3010`. O certificado inicial é da CA privada do aplicativo. Para instalar o PWA e usar o microfone, configure a confiança do certificado nos aparelhos pelo fluxo **Configurar celular ou tablet na rede da empresa**. Para acesso pela internet, configure DNS/HTTPS e `PUBLIC_URL`; não exponha a porta diretamente sem uma configuração de acesso adequada.

## Operação

- Serviço: `systemctl status caiscontrole`
- Logs: `journalctl -u caiscontrole -f`
- Reinício: `systemctl restart caiscontrole`
- Executar atualização agora: `systemctl start caiscontrole-update.service`
- Escolher atualização manual: `systemctl disable --now caiscontrole-update.timer`
- Escolher atualização automática: `systemctl enable --now caiscontrole-update.timer`
- Logs das atualizações: `journalctl -u caiscontrole-update.service`
- Dados persistentes: `/var/lib/caiscontrole` (SQLite, certificados locais, configurações e backups)
- Porta principal: TCP `3010`. As portas internas `3012` e `3013` escutam somente em loopback no container.
- Configure backup do container pelo Proxmox e mantenha também os backups SQLite do aplicativo. Um snapshot não substitui uma cópia externa.

Ao criar o container, escolha manual ou automática. Manual é o padrão e deixa o timer desligado. Automática consulta a última Release diariamente às 04:17 (horário do container, com até 20 minutos de atraso aleatório). Os dois modos usam o mesmo atualizador: ele só troca para uma versão cujo número difere do instalado. Se houver viagem em embarque ou passeio, adia a atualização. Antes de trocar, para o serviço e cria um backup SQLite; depois valida `/healthz`. Se a validação falhar, restaura o link para a versão anterior e inicia o serviço antigo. O banco e os certificados ficam em `/var/lib/caiscontrole`, fora das versões de código.

## Atualização

Para publicar uma versão nova, atualize `package.json`, gere a pasta de publicação e crie uma Release GitHub com `CaisControle-Proxmox.zip` e seu arquivo `.sha256`. No modo manual, aplique quando quiser com `systemctl start caiscontrole-update.service`. No automático, o timer fará a verificação diária. Mantenha `/var/lib/caiscontrole` intacto. O instalador inicial recusa substituir um banco existente.

## Limites

O script host foi preparado para Debian 13 amd64 no Proxmox e o instalador interno também reconhece arm64. A instalação baixa a linha Node.js 24 LTS do site oficial e verifica o SHA-256 publicado para o arquivo baixado. O processo não modifica o firewall do Proxmox nem as regras do roteador.
