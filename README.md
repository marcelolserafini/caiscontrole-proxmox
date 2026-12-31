# 🚢 CaisControle - Sistema de Embarque de Passageiros por Voz

Na versão **1.3.13**, o **Painel de métricas** apresenta dois painéis ilustrados para **Em passeio** e **Em embarque**, com foto e nome das embarcações, passageiros/capacidade e as etapas do passeio. **Ver todos** expande as listas maiores. Os seis indicadores do período mantêm seus critérios, com a data da última atualização junto do resumo. O visual se adapta ao computador, tablet e celular; gráficos, rankings e exportação continuam abaixo dos indicadores.

As listas da operação atual são independentes das datas selecionadas e mostram somente informações resumidas das embarcações. A Direção pode consultar as fotos dos barcos, sem acesso a nomes/documentos dos passageiros ou ações da operação. A linha do tempo usa abertura, saída e retorno registrados; etapas futuras aparecem como **Aguardando**. Não houve alteração de esquema nem migração de dados. A versão anterior dos fontes foi preservada em `backups/antes-redesign-metricas-1.3.12-20261027-161109`.

Na versão **1.3.12**, o administrador pode usar **Editar** nas listas de **Embarcações** e **Equipe e pilotos**. É possível alterar nome, capacidade e registro da embarcação, ou nome, função e documento do membro da equipe. O editor mantém o cadastro e sua foto; cancelar fecha sem salvar. As mudanças atualizam as opções para novos embarques e preservam os dados já registrados nos passeios existentes. Se outro administrador alterar o cadastro durante a edição, o sistema avisa e evita sobrescrever a alteração anterior.

A versão **1.3.11** foi preservada em `backups/antes-edicao-cadastros-1.3.11-20261026215008`, com o pacote anterior, os fontes e instruções de retorno. Atualize mantendo a pasta de dados, `tls-local` e `acesso-publico.json`.

Na versão **1.3.11**, clicar em **Finalizar passeio** ou **Registrar retorno** registra o retorno imediatamente, sem uma janela adicional de confirmação. Após o servidor concluir o registro, o sistema abre o manifesto e disponibiliza a embarcação para um novo embarque. Permanecem as proteções da embarcação selecionada, da versão dos dados, contra cliques repetidos e de sessão. A saída pelo botão **Liberar e iniciar passeio** continua exigindo sua própria conferência de passageiros.

Antes desta alteração, a versão **1.3.10** foi preservada em `backups/antes-retorno-direto-1.3.10-20261026214031`. Para atualizar ou voltar, pare o servidor e mantenha a pasta de dados em uso, incluindo `tls-local` e `acesso-publico.json`. Esta alteração não exige restaurar o banco. Consulte [DISTRIBUICAO_WINDOWS.md](DISTRIBUICAO_WINDOWS.md).

Na versão **1.3.10**, a caixa **Operação do cais** da central de controle passou a mostrar uma versão compacta dos cartões da operação: foto da embarcação, situação, piloto, passageiros, ocupação e horários registrados. Os filtros permitem acompanhar embarques ou passeios, e as ações abrem os detalhes, o manifesto e o registro de retorno. A lista se adapta à largura da caixa e permite rolar as embarcações sem ocupar o painel inteiro. O acesso à operação completa e a abertura de novos embarques continuam disponíveis.

Na versão **1.3.9**, o painel de métricas também apresenta a **Operação atual**, com passeios **Em passeio** e **Em embarque** e a quantidade de passageiros em cada situação. Esses indicadores incluem todas as operações ainda ativas, mesmo as iniciadas em dias anteriores, e são independentes do filtro de datas. Os indicadores, gráficos e comparações de passeios finalizados continuam usando o período selecionado. Use **Atualizar** para consultar a situação mais recente; a exportação do painel também identifica os totais da operação atual separadamente.

Na versão **1.3.8**, a tela **Iniciar novo embarque** recebeu o novo visual náutico: cartões das embarcações em atividade com foto, situação e horário de saída, destaque para a preparação e formulário com ícones, campos amplos e botão de abertura em azul e ciano. O layout se adapta ao celular e mantém as seleções de equipe, os campos obrigatórios, a recuperação de falhas e o bloqueio das embarcações que já estão em operação.

Na versão **1.3.7**, a tela **Operação do cais** reúne os embarques e passeios em um painel com fotos das embarcações, indicadores, filtros e modos de visualização em lista ou cartões. Consulte os passageiros, acompanhe o tempo desde a saída, abra o manifesto e registre o retorno pelo cartão da embarcação. **Iniciar novo embarque** abre o formulário existente, e **Ver detalhes** mantém a operação por voz e digitação. As informações são atualizadas enquanto o painel está visível; passageiros, capacidade e horários correspondem aos dados registrados no servidor.

Na versão **1.3.6**, liberar a embarcação inicia o passeio e registra a saída, mantendo o barco com a situação **Em passeio**. Quando a embarcação voltar, use **Finalizar passeio** para registrar o retorno e disponibilizá-la para um novo embarque. A lista de passageiros fica fechada após a saída, e o manifesto continua disponível durante o passeio. Passeios antigos mantêm seus registros e horários existentes.

Na versão **1.3.5**, o certificado do servidor também inclui o IP ou domínio público configurado, corrigindo o aviso de incompatibilidade com a URL ao acessar por um endereço externo. Abra `Configurar-acesso-publico.bat`, informe o endereço HTTPS completo e reinicie o servidor. A configuração fica salva na pasta de dados e a renovação preserva a autoridade certificadora e as chaves existentes. Consulte a atualização do servidor em [DISTRIBUICAO_WINDOWS.md](DISTRIBUICAO_WINDOWS.md).

Na versão **1.3.4**, o documento reconhecido permanece no rascunho quando uma revisão da fala vem sem os números. A conclusão recebe o último resultado do microfone antes de liberar a conferência. Correções manuais e a nacionalidade escolhida são preservadas. Números isolados, inclusive zero, são tratados como documento sem substituir o nome já capturado. Confira os dados antes de confirmar o embarque.

Na versão **1.3.3**, a captura de voz trata resultados repetidos ou cumulativos antes de mostrar a prévia e preencher o nome. No Android, cada toque captura uma fala, mantendo a prévia durante o reconhecimento. Reenvios idênticos não prolongam a escuta. Documentos com zeros e dígitos repetidos, assim como palavras legítimas do nome, são preservados.

Na versão **1.3.2**, a operação de embarque acompanha o novo padrão visual: seletor com foto, resumo da embarcação e equipe, ocupação, microfone central, idiomas e lista com ações de edição e remoção. O cadastro manual fica disponível ao abrir a tela. Data, hora, passageiros e duração real do embarque são atualizados com os dados da operação. O layout se adapta a computadores e celulares e mantém a conferência antes da liberação.

Na versão **1.3.1**, a conferência de liberação recebeu o novo padrão visual: cartão com foto da embarcação, indicadores de passageiros e pessoas a bordo, barra de ocupação, tabela com bandeiras e ações por passageiro. É possível voltar à inclusão manual ou à edição pela própria conferência. A liberação continua exigindo a confirmação dos dados atualizados. A foto cadastrada do barco é usada quando disponível; sem ela, aparece uma imagem ilustrativa. O layout se adapta a computadores e celulares.

Na versão **1.3.0**, cada embarcação pode manter seu próprio embarque aberto. Escolha o barco em acompanhamento na operação ou abra outro embarque; o sistema impede dois passeios abertos para a mesma embarcação e mantém a numeração diária dos passeios.

A lista de passageiros e os contadores são sincronizados com o servidor a cada dois segundos enquanto a operação está visível. Passageiros podem ser corrigidos pelo botão **Editar** antes da saída, com registro da alteração e detecção de edição concorrente. Antes de liberar a embarcação, confira o resumo atualizado, a equipe e o total de pessoas a bordo; se outro aparelho alterar a lista, será necessário conferir novamente.

Quando a conexão interromper uma confirmação, use **Verificar confirmação** ou **Repetir envio** na própria tela. O mesmo identificador de envio evita cadastrar novamente um passageiro já confirmado. Os rascunhos e as confirmações pendentes ficam apenas na memória da sessão; depois de recarregar a página ou entrar novamente, confira a lista antes de repetir o cadastro.

O servidor cria um **backup automático diário** enquanto está ligado e mantém as últimas **30 cópias automáticas verificadas**. Se estiver desligado na virada do dia, faz a cópia na próxima inicialização. O estado e as falhas aparecem em **Backup e restauração**. Backups manuais e anteriores à restauração são preservados. Continue guardando cópias fora do computador servidor.

Em **Histórico de passeios** ou **Relatório diário**, abra **Exportar planilha CSV** e combine período, embarcação, piloto e nacionalidade. O relatório contém os passeios finalizados, com totais por viagem e nacionalidade, e abre no Excel. Não inclui nomes nem documentos dos passageiros.

Os detalhes da implantação e do backup anterior estão em [MELHORIAS_1.3.0.md](MELHORIAS_1.3.0.md).

Na versão **1.2.2**, o embarque por voz preserva dígitos repetidos e zeros iniciais, confirmações preservam novos rascunhos e histórico/relatório descartam respostas de consultas anteriores. As alterações operacionais e sua auditoria são gravadas na mesma transação. O cadastro de barcos reconhece nomes Unicode equivalentes, e a restauração verifica as migrações na cópia temporária antes de substituir o banco atual.

Novas instalações começam sem embarcações ou tripulantes de demonstração. Depois de criar o administrador, cadastre a frota, os pilotos e os embarcadores antes da primeira viagem. Reiniciar o sistema preserva os cadastros existentes e não recria exemplos em tabelas vazias.

A distribuição Windows possui `CaisControle.exe`, runtime incluído, campos de IP e porta, log e ferramentas de backup/restauração. Ao abrir o executável, confira os parâmetros e clique em **Iniciar**; o início automático vem desativado. Consulte [DISTRIBUICAO_WINDOWS.md](DISTRIBUICAO_WINDOWS.md).

Para gerar os pacotes atualizados no projeto, execute `npm run build`. O comando verifica testes, runtime e executável, cria o pacote completo em `dist` e atualiza `CaisControle-Para-Outro-Computador.zip` na raiz, preservando o ZIP anterior. O pacote de transferência começa com a pasta `dados` vazia e não leva informações reais desta instalação.

Escolher um IP local no launcher não altera a configuração de rede do Windows. A porta salva é passada ao servidor pelo próprio launcher. **Iniciar com o Windows** abre a janela no login do usuário, sem administrador; **Iniciar servidor automaticamente** é uma escolha separada. As duas opções começam desmarcadas e só são habilitadas quando o usuário as escolhe.

## Acesso e contas

Os ícones de bandeiras em `public/flags/` são do projeto [Twemoji](https://github.com/jdecked/twemoji), licenciados em CC BY 4.0 (texto em `public/flags/LICENSE-GRAPHICS.txt`).
Os nomes dos países e territórios em `public/paises.js` vêm do [Unicode CLDR](https://github.com/unicode-org/cldr-json).

Cada passeio recebe um número sequencial na data local de abertura. A contagem recomeça em 1 a cada dia e o número fica salvo no histórico e no manifesto.

No pacote Windows, o primeiro início do servidor cria o administrador e mostra a senha inicial. No projeto executado diretamente com Node, use `npm run criar-admin`. Guarde a senha e troque-a em **Minha conta** após entrar. Em uma base que já possui usuários, crie novos operadores e administradores pela tela de usuários do administrador.

Cada usuário tem uma sessão de até 8 horas. O perfil **operador** pode abrir e finalizar viagens, embarcar e remover passageiros e consultar manifestos. O perfil **administrador** também pode cadastrar embarcações, tripulantes, criar ou desativar usuários e consultar logs. Ao desativar ou mudar a senha de um usuário, as sessões anteriores são encerradas.

As abas abertas compartilham a sessão sem invalidar as confirmações umas das outras. Sair da conta cancela as consultas pendentes para que respostas antigas não reapareçam depois.

O arquivo local `ACESSOS_USUARIOS.txt` continua recebendo os logins e senhas em texto claro nos cadastros e alterações, conforme a configuração operacional escolhida. Se sua gravação falhar, o sistema informa um aviso; a alteração de senha e o encerramento das sessões anteriores continuam válidos.

O histórico aceita busca por nome ou documento de passageiro, embarcação e intervalo de datas da abertura da viagem. Os filtros podem ser combinados e a lista é paginada.

Cada nova viagem guarda também o registro da embarcação usado na abertura, para mantê-lo no manifesto mesmo que o cadastro seja alterado depois. Na atualização de bases anteriores, os passeios recebem o registro atualmente disponível no cadastro; não é possível reconstruir alterações antigas que não tenham sido salvas. A atualização do banco ocorre automaticamente na próxima inicialização.

Se a geração do QR Code falhar, o manifesto continua disponível para consulta e impressão, com um aviso. Repetir a finalização de uma viagem já encerrada devolve seu manifesto sem alterar novamente o horário ou duplicar o registro de encerramento. Erros no embarque manual preservam os campos preenchidos.

As ações de login, saída, troca de senha, usuários, cadastros, viagens e passageiros ficam registradas em **Minha conta → Logs de ações** para administradores.

Use o endereço HTTPS da porta 3010. A porta HTTP 3011 foi desativada. Faça cópias regulares do arquivo `embarque.db` usando o recurso de backup do SQLite; uma cópia anterior à implantação de login está na pasta `backups`.

Sistema de gestão de embarque de passageiros em cais e portos com reconhecimento de voz inteligente via celular e geração de manifesto de viagem oficial.

---

## ⚡ Como Iniciar o Servidor

Você pode iniciar de duas formas simples:

1. **No pacote Windows:** abra `CaisControle.exe`, confira IP e porta e clique em **Iniciar** para salvar os parâmetros e iniciar o servidor.
2. **Na instalação existente deste projeto:** abra `abrir_compilado.bat` para usar o executável e a pasta de dados atual, após encerrar a instância anterior. O arquivo é atualizado pelo build.
3. **Ou pelo terminal do projeto**:
```bash
npm start
```

---

## 📱 Como Acessar no Celular

No navegador do celular ou tablet conectado ao Wi-Fi do cais, abra o endereço mostrado em **Conexão com celular** no sistema. O QR Code dessa tela abre o mesmo endereço no aparelho. O IP depende da rede atual do computador.

### Instalar como aplicativo

O CaisControle agora tem um aplicativo web instalável (PWA), com ícone próprio e abertura em janela independente, para Android, iPhone e iPad. Não é necessário baixar um APK nem acessar uma loja.

- **Android:** abra no Chrome, toque em **Instalar aplicativo** na tela de login e siga as orientações. Quando disponível, o botão **Instalar CaisControle** abre a instalação; também é possível usar o menu ⋮ → **Instalar aplicativo / Adicionar à tela inicial**.
- **iPhone/iPad:** abra no Safari → **Compartilhar** → **Adicionar à Tela de Início**. Se houver a opção **Abrir como App**, mantenha-a ativada.
- Depois de entrar, o botão **⤓** no cabeçalho e a tela de conexão também oferecem as orientações.

Use HTTPS com certificado confiável no aparelho. Ignorar o aviso de um certificado autoassinado não garante a instalação nem o funcionamento do microfone e do service worker. O layout se adapta ao toque, à orientação da tela e às áreas reservadas do aparelho.

### Uso na rede interna da empresa

O sistema permanece neste computador e os aparelhos devem estar conectados ao Wi-Fi da empresa. O computador precisa continuar ligado e com o servidor iniciado. Não é necessário domínio ou hospedagem.

Na primeira utilização de cada aparelho, abra o link **Configurar celular ou tablet na rede da empresa** na tela de login. Instale o certificado local, reabra o navegador e então instale o aplicativo. O passo a passo está em [GUIA_APLICATIVO_LOCAL.md](GUIA_APLICATIVO_LOCAL.md).

Se a empresa já disponibiliza o sistema por um endereço público, configure esse endereço no servidor para que ele conste no certificado e no QR Code. Por exemplo, `https://177.73.97.198:9040` pode usar uma porta pública diferente da porta interna configurada no executável. O assistente salva apenas o endereço de acesso; a porta interna permanece a mesma. Os aparelhos precisam confiar na CA do servidor em uso.

A instalação não permite embarcar sem comunicação com o servidor. Em uma abertura posterior sem conexão, o aplicativo apresenta uma tela para reconectar. O service worker guarda somente essa tela pública: não armazena respostas da API, fotos privadas, manifestos, credenciais nem envia embarques em segundo plano. Se uma confirmação for interrompida, confira a lista antes de repetir.

---

## 🌐 Reconhecimento de voz no aparelho

A interface atual usa a API de reconhecimento de voz do navegador. O suporte varia conforme aparelho e navegador, exige permissão de microfone e pode depender de internet. O arquivo `transcribe_server.py` não é usado pelo fluxo atual de `public/app.js`.

O operador seleciona o idioma disponível na tela e toca no microfone. O texto aparece durante a fala, e uma pausa de aproximadamente 1,3 segundo conclui a captura; tocar novamente também conclui. Confira nome e documento antes de confirmar o embarque. Quando o reconhecimento não estiver disponível, use a digitação manual.

---

## 🎯 Fluxo de Operação

1. **Abertura da Viagem**:
   - Selecione a **Embarcação** (com controle automático de lotação máxima).
   - Indique o **Piloto / Comandante**, **Co-piloto**, **Tripulação** e o **Embarcador no dia**.
   - Clique em **"Abrir Embarque da Embarcação"**.

2. **Cadastro dos Passageiros por Voz**:
   - O passageiro chega ao cais e fala seu nome e documento (ex: *"Carlos Eduardo da Silva RG 12345678"*).
   - O sistema transcreve a fala e preenche o card de conferência.
   - O operador confere os dados e clica em **[OK - Confirmar Embarque]** (ou tecla Enter).
   - *(Opcional)*: Ative o **"Modo Escuta Contínua"** para agilizar a fila sem precisar tocar no microfone a cada pessoa.

3. **Saída da embarcação**:
   - Ao encerrar a fila, confira os passageiros e use **Liberar e iniciar passeio**.
   - O sistema registra o horário da saída e mantém a embarcação **Em passeio**, sem permitir novos embarques nesse barco até o retorno.
   - O sistema gera o **Manifesto Oficial** com:
     - Dados da embarcação e tripulação completa.
     - Total de vidas a bordo (Passageiros + Tripulantes).
     - Lista numerada de todos os passageiros com nome, documento e horário.
     - Código QR para conferência rápida e campos para assinatura.
     - Botões para **Imprimir / Salvar em PDF** ou **Compartilhar no WhatsApp**.

4. **Retorno e finalização**:
   - Quando o barco voltar, selecione a embarcação **Em passeio** e use **Finalizar passeio**, ou clique em **Registrar retorno** no cartão correspondente.
   - O clique envia o registro imediatamente, sem outra janela de confirmação. Após o sucesso, o sistema registra o horário, finaliza o passeio, libera o barco para o próximo embarque e abre o manifesto.
   - Os relatórios e indicadores de passeios finalizados passam a incluir esse passeio após o retorno. A data usada para agrupar os passeios continua sendo a data de abertura do embarque.
