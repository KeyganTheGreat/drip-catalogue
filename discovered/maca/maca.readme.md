<div align="center">

<img src="docs/telas/icone.png" alt="Ícone do MACA" width="128" height="128">

# MACA

**Um quadro onde Claude Code, Codex e OpenCode trabalham juntos no seu projeto.**<br>
Você desenha quem fala com quem, faz um pedido e acompanha cada conversa, comando e arquivo alterado.

[![CI/CD](https://github.com/baku01/MACA/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/baku01/MACA/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/baku01/MACA?label=release&color=e8843c)](https://github.com/baku01/MACA/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/baku01/MACA/total?color=e8843c)](https://github.com/baku01/MACA/releases)
![macOS 15+](https://img.shields.io/badge/macOS-15%2B-555?logo=apple)
![Blood](https://img.shields.io/badge/feito%20em-Blood-8b1e2d)
[![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)](LICENSE)

[Instalação](#instalação) · [Primeiros passos](#primeiros-passos) · [Como funciona](#como-funciona) · [Recursos](#recursos) · [Privacidade](#privacidade) · [Problemas comuns](#problemas-comuns) · [Desenvolvimento](#desenvolvimento)

</div>

![Doze agentes ligados por fios, com a lista de quem trabalha, espera ou precisa de você e a conversa ao lado](docs/telas/quadro.jpg)

## Visão geral

Cada cartão do quadro é uma **CLI de verdade**, com a sua conta e as suas configurações. Cada fio diz quem
pode falar com quem e em que direção. O MACA leva as mensagens, guarda as conversas e mostra o que acontece.

- **Agentes que conversam:** um orquestrador pergunta, delega e junta as respostas. O seu pedido
  original acompanha cada delegação, palavra por palavra.
- **Projetos:** abra uma pasta e a equipe trabalha nela. Trocar de projeto não interrompe quem está
  trabalhando no outro, e as conversas voltam quando você volta.
- **Arquivos:** veja o diff desde o pedido, quem editou cada arquivo, e desfaça um arquivo ou tudo. A árvore do
  projeto fica ao lado, com o código colorido e os erros do compilador ou linter sob a linha.
- **Atividade de cada agente:** o pedido que chegou, os comandos, a saída e as edições, ao vivo.
- **Topologias prontas e suas:** comece por um modelo ou desenhe o seu e salve.
- **Treze temas e dois estilos**, um deles desenhado à mão. O ícone acompanha.
- **Navegador no quadro:** uma página de verdade num cartão. Ligue um agente a ela por um fio e ele abre, lê e testa o site.
- **Nativo:** a interface não é uma página web, e não há servidor. O app inteiro é escrito em Blood.

As telas deste README usam dados de demonstração.

## Instalação

| Plataforma | Arquivo | Como instalar |
|---|---|---|
| macOS 15 ou posterior, Apple Silicon ou Intel | `MACA-<versão>-macos.zip`, na [última release](https://github.com/baku01/MACA/releases/latest) | Descompacte e mova `MACA.app` para **Aplicativos**. |

**Na primeira abertura**, o macOS avisa que não pôde verificar o desenvolvedor: o app é assinado com um
certificado próprio do projeto, sem notarização da Apple. Se você confia na origem, tente abrir e depois vá em
**Ajustes do Sistema → Privacidade e Segurança → Abrir Mesmo Assim**
([orientações da Apple](https://support.apple.com/pt-br/102445)).

Depois disso o app **se atualiza sozinho**. Veja [Atualização automática](#atualização-automática).

### Requisitos

Ao menos uma destas CLIs, instalada e com login feito:

| CLI | Como instalar |
|---|---|
| [Claude Code](https://claude.com/claude-code) | `curl -fsSL https://claude.ai/install.sh \| bash` |
| [Codex](https://developers.openai.com/codex/cli) | `npm install -g @openai/codex` |
| [OpenCode](https://opencode.ai) | `curl -fsSL https://opencode.ai/install \| bash` |

Para acompanhar as mudanças, também o git (`xcode-select --install`). O uso conta na sua conta de cada CLI.

## Primeiros passos

1. Na tela inicial, escolha a pasta do seu código (⌘O). Nas próximas vezes, Enter continua de onde você parou.
2. O quadro começa vazio: clique em **Claude Code**, **Codex** ou **OpenCode** para pôr o primeiro agente. Ponha outros
   em **+ Adicionar** e arraste da borda de um cartão até o outro para ligá-los, ou parta de uma
   **Equipe pronta…**.
3. Clique em um agente e abra **Ajustes** (⌘4) para escolher a CLI, o modelo e o acesso. Comece com
   **Escrita** em quem vai alterar arquivos.
4. Escreva o pedido à direita e tecle Enter. Acompanhe em **Conversa** (⌘1), **Atividade** (⌘2) e
   **Arquivos** (⌘3).
5. Gostou? **Pedir commit**. Não gostou? **Desfazer tudo**.

## Como funciona

```mermaid
flowchart LR
    VOCE["Você"] -->|pedido| MACA
    subgraph MACA["MACA"]
        ROTA["Roteador<br>fios, limites e registro"]
    end
    MACA <-->|stream-json| CLAUDE["Claude Code"]
    MACA <-->|app-server| CODEX["Codex"]
    MACA <-->|Agent Client Protocol| OPEN["OpenCode"]
    CLAUDE -.->|"ask_agent (MCP)"| ROTA
    CODEX -.->|"ask_agent (MCP)"| ROTA
    OPEN -.->|"send_message (MCP)"| ROTA
```

1. **Cada agente tem uma CLI própria**, aberta enquanto trabalha, pelo canal estruturado que ela oferece.
   Nada é lido da tela. Parada por 2 minutos, ela fecha; no próximo pedido, retoma a mesma conversa.
2. **Os agentes falam entre si por ferramentas MCP** que o próprio MACA oferece. Um agente só alcança quem
   está ligado a ele por um fio.
3. **Cada mensagem fica no registro**, com a origem. Clique em uma resposta para ver o caminho até o pedido.

| Fio | O que faz |
|---|---|
| **Sob demanda** | O agente decide quando perguntar ou enviar uma mensagem. |
| **Automático** | A resposta final de cada turno segue sozinha para o próximo. |

O porquê das escolhas, com medições, está em [como o MACA fala com as CLIs](docs/pesquisa/protocolo.md).

## Recursos

### Projetos

Ao abrir uma pasta, o quadro, as conversas e o histórico passam a ser dela. Nada é gravado na pasta além do
que os agentes fizerem. Se ela mudar de nome, abra de novo: o MACA a reconhece.

A tela inicial abre com o app e volta com **⇧⌘H**, sem parar ninguém: ela lista os projetos recentes, com o ramo do git
e quando foram usados, e mostra quem ainda trabalha. Setas e Enter bastam para escolher.

Nela e no menu do projeto, **Descarregar** fecha as CLIs de um projeto fora da tela e libera a memória. As conversas
ficam. Também serve para parar um projeto que ainda trabalha.

### Arquivos

![Árvore do projeto ao lado de um arquivo aberto, com um aviso do linter sob a linha](docs/telas/arquivos.jpg)

O MACA fotografa a pasta antes de cada pedido, em um repositório git só dele, guardado com os dados do app. O
**seu** repositório não é tocado: nem índice, nem stash, nem ramos. Funciona também em pastas sem git.

- Compare **desde o pedido** ou **desde o commit**.
- Clique em uma linha para levá-la ao próximo pedido, com arquivo e número.
- **Todos** mostra a pasta inteira, com os ignorados em cinza. Cada tipo de arquivo tem o seu ícone, nas cores e no
  traço do tema. **⌘P** acha um arquivo pelo nome e **⌘5** põe a lista e o arquivo lado a lado. Aqui só se lê: para
  editar, **··· → Abrir no editor**.
- **Markdown** abre formatado para leitura. **Fonte** mostra o texto com as linhas, para comentar.
- **Refazer** traz de volta o que você acabou de desfazer. Arquivos ignorados pelo git ficam de fora.

### Atividade do agente

![Atividade do Pesquisador com o pedido, um comando, a saída e a edição](docs/telas/atividade.jpg)

Role para cima para pausar e clique em **Ir para o fim** para voltar. No Codex a saída de um comando aparece
enquanto ele roda; o Claude Code e o OpenCode só a entregam no fim.

### Pedidos

Tem mais de uma coisa para pedir? Escreva e tecle **⌥Enter**: o pedido entra na fila e começa quando a equipe termina
o anterior. Enter continua complementando o trabalho em andamento. Se algo falha ou você para, a fila espera você.

**⌘6** troca o quadro pela lista de pedidos: o que precisa de você, o que anda, o que espera e o que acabou. Clique em
um pedido para ver só a conversa e as mudanças dele, e desfaça um pedido sem perder o que veio depois.

### Terminal

O botão **Terminal**, na barra de cima, ou **⌘T** abre um terminal seu sob o quadro, com o mesmo ambiente dos agentes, na pasta do agente selecionado ou na do
projeto. ⌘T de novo o recolhe, e o que roda nele continua. Cada projeto tem as suas abas (**⇧⌘T** abre outra, **⌘W**
fecha). **⌘clique** em `arquivo:linha` abre o arquivo em **Arquivos**. Fechar o app encerra os terminais.

O seu prompt e os seus plugins valem aqui como em qualquer terminal. Sem um prompt próprio no zsh, o MACA mostra pasta,
ramo, mudanças, falha e duração, sugere comandos do seu histórico (**→** aceita) e completa com **Tab**. Os seus
arquivos de configuração só são lidos.

### Navegador

**+ Adicionar → Navegador** põe uma página no quadro, no tamanho de computador, tablet ou celular. Use-o sozinho ou
puxe um fio de um agente até ele: só quem tem o fio pode abrir endereços, ler a página, clicar, preencher, capturar a
tela e ver o console. Cortar o fio tira o acesso na hora. Enquanto você mexe na página, o agente espera.

Senhas e envio de arquivos ficam com você, e downloads, câmera e microfone são recusados. Cada quadro tem os seus
cookies e sessões; **Ajustes → Apagar dados** os remove. Um agente ligado age com as contas em que você entrar ali.

### Verificação

Se o projeto tem compilador ou linter conhecido (`tsc`, ESLint, Cargo, Ruff, `go vet`, Blood), os agentes podem
rodá-lo com a ferramenta `check_problems` e recebem os erros com arquivo e linha, começando pelo que mudaram.
Ao fim de um pedido que mudou arquivos, o app também verifica: os problemas aparecem em **Arquivos**, e **Pedir
correção** escreve o pedido para você enviar. Nada é instalado, e a verificação roda no mesmo cercado da **Escrita**.

### Limites e consumo

No rodapé da lateral fica quanto do limite do seu plano cada CLI da equipe já usou, na janela mais apertada, como
a própria CLI informa. Com a lateral fechada, o aviso só aparece na barra a partir de 75%. Um clique mostra as outras
janelas, quando cada uma renova e o que os turnos feitos no MACA gastaram hoje, em 7 e em 30 dias. O valor em
dólares é uma estimativa pela tabela da API: a assinatura não o cobra à parte. Quem usa chave de API não tem limite de
plano a mostrar, e o OpenCode não informa o dele.

### Conversa e painéis

O seu pedido fica à direita; a resposta vem num cartão, com títulos, listas, tabelas e código formatados e um botão
para copiar tudo ou só um bloco. Perguntas entre agentes, comandos e saídas ficam recuados e, quando o pedido termina,
viram uma linha que você abre quando quiser. No quadro, cada cartão diz em poucas palavras o que o agente faz agora.
Arraste as bordas da lateral, do painel e da lista de arquivos para mudar a largura; dois cliques voltam ao tamanho normal.

Na **Conversa**, cada resposta mostra os tokens que gastou, quantos vieram do cache e o valor estimado; a linha que
encerra o pedido mostra o total. Abra a resposta para ver a conta separada por entrada, cache, saída e modelo.

### Acesso

| Nível | O que o agente pode fazer |
|---|---|
| **Leitura** | Lê e pesquisa. |
| **Escrita** | Altera arquivos e roda comandos só dentro da pasta do projeto, com caches e temporários liberados. O *sandbox* é o da própria CLI ou o do macOS; comandos que você excluiu dele nas configurações do Claude Code rodam fora. |
| **Total** | Sem restrição. |

Como ao usar as CLIs no terminal, *hooks* e servidores MCP configurados no repositório aberto também rodam.

### Aparência

| [Desenho](docs/telas/desenho.jpg) | [Catppuccin Mocha](docs/telas/catppuccin.jpg) |
|---|---|
| ![Quadro no estilo desenhado à mão](docs/telas/desenho.jpg) | ![Quadro com o tema Catppuccin Mocha](docs/telas/catppuccin.jpg) |

Em **Configurações → Aparência** (⌘,) há temas como Catppuccin, Solarized, Gruvbox, Nord, Tokyo Night, Dracula e
Rosé Pine, no estilo **Central** ou **Desenho** (caneta no papel; nos temas
escuros, giz no quadro-negro). Cada agente tem cor e formato próprios.

### Atalhos

| Atalho | Ação | Atalho | Ação |
|---|---|---|---|
| ⌘O | Abrir projeto | ⌘K | Paleta de comandos |
| ⌘1 a ⌘4 | Conversa, Atividade, Arquivos, Ajustes | ⌘J | Próxima pendência ou resposta |
| ⌘. | Parar tudo | Espaço | Espiar um agente |
| ⌘P | Buscar arquivo | ⌘5 | Ampliar o painel |
| ⌘+ e ⌘− | Tamanho da interface inteira | ⌘9 | Enquadrar |
| ⌘T | Terminal | ⌘6 | Quadro ou Pedidos |
| ⇧⌘H | Tela inicial | ⌘, | Configurações |

A lista inteira está em **Configurações → Atalhos e gestos**.

### Atualização automática

Ao abrir, e depois a cada 6 horas, o app procura a última release deste repositório e baixa a versão nova em
segundo plano. Ele só a aceita se o SHA-256 conferir **e** a assinatura for a do certificado do projeto. A
troca acontece quando você fecha o app, ou na hora, em **Atualizar**. Para não esperar, use **MACA → Verificar atualizações…**; **MACA → Sobre o MACA** mostra a
versão e a compilação. Conversas, quadros, ícone escolhido e
permissões do macOS continuam.

### Sem janela

```sh
/Applications/MACA.app/Contents/MacOS/maca run grafo.json "primeiro pedido" "segundo pedido"
```

## Privacidade

O MACA não tem servidor, conta nem telemetria.

| O que | Para onde vai |
|---|---|
| Pedidos, arquivos lidos e respostas | Para o serviço de cada CLI, como ao usá-la no terminal. |
| Mensagens entre agentes | Ficam no Mac até entrarem na conversa de outra CLI, que as envia ao serviço dela. |
| Quadros, conversas, registro e fotos da pasta | Só no Mac, em `~/Library/Application Support/MACA`. |
| Limites do plano | A CLI os pergunta ao serviço dela. O MACA não lê senhas nem chaves. |
| Consumo | Só números e o modelo, no Mac. No máximo uma vez por dia, a tabela pública de preços vem do models.dev. |
| Navegador | Os sites que você ou um agente abrir. O que o agente lê ou captura vai para o serviço da CLI dele. Cookies ficam no Mac. |
| Atualização | Uma consulta à página de releases do GitHub. |

## Problemas comuns

| Sintoma | O que conferir |
|---|---|
| "A CLI não foi encontrada no PATH" | O MACA usa o ambiente do seu shell de login. Abra o terminal do macOS e rode `claude`, `codex` ou `opencode`. Se funcionar lá, use **Configurações → CLIs → Procurar de novo**. Se ainda assim o app não a achar, [abra uma issue](https://github.com/baku01/MACA/issues) com o caminho que `which` mostra. |
| A CLI pede login | Entre pela própria CLI no terminal e envie o pedido de novo. |
| O agente não altera arquivos | Confira o **Acesso à máquina** em **Ajustes** do agente. O padrão é **Leitura**. |
| O orquestrador faz tudo sozinho | Marque **Orquestrador** nos ajustes dele. Com modelos menores, pedir nas instruções não basta. |
| Um servidor iniciado por um agente parou | Ele fecha junto com a CLI, após 2 minutos parada. Rode servidores longos no terminal (⌘T). |
| O Mac dormiu no meio do trabalho | Com um agente trabalhando, ele não dorme por falta de uso. Fechar a tampa ainda o faz dormir. |
| O macOS nega acesso à pasta | **Ajustes do Sistema → Privacidade e Segurança → Arquivos e Pastas → MACA**. |

## Desenvolvimento

O app é escrito em [Blood](https://github.com/anomalyco/blood) 0.0.30 e precisa do Xcode ou das Command Line
Tools.

```sh
blood run                                # abre a janela
blood test                               # testes de unidade e de interface
tools/empacotar.sh                       # monta build/MACA.app
python3 tests/integracao.py build/maca   # o motor com CLIs de mentira, sem gastar tokens
```

Use `MACA_HOME=/uma/pasta` para não mexer nos seus dados.

| Arquivo | Conteúdo |
|---|---|
| `src/core.blood` | O roteador: quem recebe o quê e quando cada agente roda. Sem processos nem relógio. |
| `src/engine.blood` | Turnos, conversas, servidor MCP e registro. |
| `src/host.blood` | Os processos das CLIs, e como vários agentes Codex ou OpenCode dividem um. |
| `src/provider.blood`, `src/channel.blood` | As três CLIs: opções, acesso e protocolo. |
| `src/changes.blood` | As fotos da pasta, o diff e o desfazer. |
| `src/env.blood`, `src/problems.blood`, `src/slots.blood` | O ambiente do shell de login, a verificação do projeto e a cota que divide os núcleos entre as builds. |
| `src/app.blood`, `src/shell.blood` | O estado da janela e o que ele pede ao sistema. |
| `src/home.blood`, `src/settings.blood` | A tela inicial, o convite do quadro vazio e as Configurações. |
| `src/draw.blood` e vizinhos | O desenho da interface. |

### Releases

Todo push na `main` que passa nos testes vira uma release, com a versão seguinte à última tag. Para conferir
sem publicar, ponha `[sem release]` no título do commit. Para subir `minor` ou `major`, rode o workflow
[CI/CD](.github/workflows/ci.yml) à mão. Mudanças só na documentação não publicam.

Quem mantiver um fork precisa de um certificado próprio em `empacotamento/certificado.pem`, da chave no segredo
`MACOS_SIGNING_KEY` e do endereço do repositório em `src/update.blood`.

## Créditos e licença

A ideia de ligar agentes em um quadro deve muito ao [Maestri](https://www.themaestri.app). O MACA é um projeto
independente, sem vínculo com ele, com a Anthropic, com a OpenAI ou com o OpenCode.

Código sob a [licença MIT](LICENSE).
