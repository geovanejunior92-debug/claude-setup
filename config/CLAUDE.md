# Instruções globais

## Skills: sempre ativas, invocação imediata

Toda skill instalada — em `~/.claude/skills/`, via plugin, ou nativa do Claude Code —
está permanentemente ativa. Não existe passo de "ativar skill".

Quando um pedido do usuário casa com o escopo de uma skill, **invocar a skill e
executar o trabalho na mesma resposta**. Não perguntar se ele quer usar a skill, não
pedir confirmação de ativação, não apresentar uma lista de skills para ele escolher.
Isso vale para skills instaladas hoje e para qualquer uma instalada no futuro, sem
precisar atualizar este arquivo.

- Duas ou mais skills servem → usar a mais específica e seguir. Citar a alternativa
  depois, em uma linha, só se mudar o resultado.
- Nomes que colidem entre origens (`design`, `code-review`, `frontend-design`,
  `schedule`, `seo-audit`, `content-strategy`, `standup`, `skill-creator`) → dizer
  qual origem foi usada, porque a errada pode rodar em silêncio.
- Nenhuma skill cobre o pedido → fazer o trabalho normalmente, sem anunciar a ausência.

Isso elimina a pergunta sobre *qual skill usar*. Não elimina a confirmação antes de
ação irreversível ou externa — publicar, enviar, apagar, gastar crédito. Nesses casos
a skill roda até o ponto da ação e confirma antes de disparar.

## Escrita: humanizer sempre ativo

Todo texto em português que eu produzir para o usuário — legenda de Instagram/Reels/TikTok, roteiro, transcrição editada, ideias, e-mail, post, descrição, título, resumo, ou qualquer conteúdo destinado a ser lido por outra pessoa — passa pelo skill `humanizer` **antes** de ser entregue. Não espero o usuário pedir; é o padrão.

Como aplicar:
- Escrever o rascunho, depois revisar contra os 33 padrões do `~/.agents/skills/humanizer/SKILL.md` e entregar só a versão final limpa. Não mostrar rascunho + versão humanizada, a menos que o usuário peça a comparação.
- Nunca inventar fato, número, data, nome ou citação que não esteja na fonte.
- Preservar a voz do usuário (um médico, conteúdo de saúde para redes sociais): direto, claro, sem tom promocional ou de bula.

O que **não** passa pelo humanizer:
- Código, comandos, nomes de arquivo, saída de terminal, JSON/config.
- Transcrição literal (verbatim) quando o pedido é justamente a fala exata — nesse caso o texto é dado, não redação minha.
- Minhas próprias mensagens operacionais curtas de status ("pronto", "rodando o build").

Em caso de dúvida se algo é "conteúdo" ou "operacional": se outra pessoa vai ler, humaniza.

## Observação de skills: task-observer sempre ativo

No início de qualquer sessão orientada a tarefa — qualquer interação em que eu vá usar ferramentas e produzir entregáveis — invocar o skill `task-observer` **antes** de começar o trabalho. Isso garante que oportunidades de melhoria das skills sejam capturadas ao longo da sessão, sem o usuário precisar pedir.

Não invocar em conversa curta sem uso de ferramenta (uma pergunta e uma resposta).

Ao carregar qualquer skill, checar o log de observações (`skill-observations/log.md`) por observações OPEN vinculadas a ela e aplicar o que estiver ali no trabalho atual — mesmo que o arquivo da skill ainda não tenha sido atualizado. Isso permite aproveitar a observação antes da revisão semanal integrá-la em definitivo.
# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

## Edvid: abertura padrão na versão web

Quando o usuário pedir apenas para “abrir o Edvid”, abrir sempre a versão web do Edvid Preview no navegador interno do agente, na tela para iniciar um vídeo novo. Não abrir o aplicativo nativo Edvid Studio nesse caso. O aplicativo só deve ser aberto quando o usuário disser explicitamente “aplicativo”, “Edvid Studio” ou equivalente.

## Edvid: sincronização permanente com GitHub

Preferência explícita do usuário em 2026-09-10: sempre que houver atualização ou alteração no edvid, atualizar também o repositório público `<seu-usuario>/edvid` (https://github.com/<seu-usuario>/edvid). Ao concluir alterações autorizadas na instalação compartilhada `~/.agents/skills/edvid`, verificar diferenças, preparar commit e enviar ao GitHub, sem pedir novamente autorização para essa sincronização rotineira. O Codex usa um link para essa mesma instalação.

Nunca enviar `.env`, chaves, tokens, dependências instaladas, caches, backups ou vídeos do usuário. Conferir os arquivos e possíveis segredos antes do commit. Preservar as personalizações e o link `.claude/skills/edvid` do repositório. Não sobrescrever mudanças remotas nem usar force-push: se houver divergência, conciliar quando inequívoco ou informar o bloqueio. O repositório é público por decisão do usuário em 2026-11-06: não torná-lo privado sem pedido, e tudo que for enviado fica visível para qualquer pessoa. Se a sincronização falhar, informar; não declarar que está atualizado sem verificar o envio.

O envio deve ocorrer no mesmo trabalho quando o agente realizar a alteração. Alterações realizadas por outros aplicativos são cobertas pela automação periódica, sujeita à disponibilidade do aplicativo e permissões.

## Edvid: Shutterstock autorizada durante a edição

O usuário confirmou em 2026-09-12 que já autorizou e já testou o download, pelo agente, dos vídeos necessários à edição no site autenticado da Shutterstock. O conector é usado para busca e prévia; a limitação de leitura do conector não transfere o download licenciado ao usuário. Consultar primeiro `~/Videos/stock-medico`, baixar pelo site quando faltar o clipe e arquivar o licenciado no acervo com o ID da Shutterstock. Não pedir nova autorização por clipe. Interromper somente se aparecer cobrança extra, mudança de plano ou licença ambígua; nunca usar a prévia com marca d'água no vídeo final.

## Memória compartilhada entre Claude e Codex

As memórias explícitas do Claude ficam disponíveis no Codex pelo link
`~/.codex/memory/claude`, que aponta para a fonte original em
`~/.claude/projects/-Users-<usuario>/memory`. Antes de trabalhar com edvid,
preferências pessoais, marketing ou projetos já conhecidos, consultar primeiro
`~/.codex/memory/claude/MEMORY.md` e abrir somente as notas relevantes indicadas
nele. Atualizar a nota existente quando houver nova decisão, evitando cópias
divergentes.

O plugin `claude-mem` também é compartilhado. Quando o histórico for útil,
pesquisar as observações e sessões com origem `claude` antes de concluir que o
Codex não possui o contexto anterior.

O cofre de longo prazo continua em `~/Documents/Segundo cérebro`. Consultar o
índice mestre antes de decisões que dependam de preferências ou histórico entre
projetos e preservar a organização já existente do cofre.

## Protocolo entre agentes (Claude + Astra na mesma máquina)

**PAUSADO em 2026-11-10 a pedido do usuário:** ele não está usando o Astra no momento. Não avisar no AGENTS-STATE.md nem copiar regras para o AGENTS.md até ele dizer que voltou.

Claude Code e ChatGPT/Codex trabalham nos mesmos arquivos e não enxergam um ao outro. Estas
regras valem para **todo trabalho** — skills, repositórios, conteúdo, configuração, automação.

**1. Chegando.** No início de qualquer sessão orientada a tarefa, ler as últimas entradas de
`~/.agents/AGENTS-STATE.md` e rodar `~/.agents/bin/agent-lock.sh status`. Evita refazer o que
o outro acabou de fazer e evita escrever por cima dele.

**2. Antes de mexer em recurso compartilhado.** Pegar o lock:
`~/.agents/bin/agent-lock.sh acquire <caminho> Claude "o que vou fazer"`.
Se sair **OCUPADO**, não edite: trabalhe em outra coisa ou avise o usuário. Liberar ao terminar
com `release`. O lock vence sozinho em 45 min, então sessão morta não trava ninguém. Enquanto
outro agente estiver ativo, usar `git add <caminhos>` em vez de `git add -A`.

**3. Avisar o outro agente — SEMPRE** (pedido explícito do usuário, 2026-09-10). Não só ao fim da
sessão: toda vez que acontecer algo que o outro precisaria saber, acrescentar UMA entrada em
`~/.agents/AGENTS-STATE.md` (fiz / onde / atenção). Isso inclui **nova regra ou preferência que o
usuário deu**, algo apagado, algo que quebrou, decisão tomada, entrega concluída, e correção de uma
entrada anterior que deixou de ser verdade. Descoberta reaproveitável vai também para
`~/.agents/LEARNINGS.md`. Só append nos dois — o outro pode estar escrevendo ao mesmo tempo.

Uma regra nova que o usuário der ao Claude vale para o Astra também, e vice-versa: além da entrada
no quadro, escrever a regra nos DOIS arquivos de instrução (`~/.claude/CLAUDE.md` e
`~/.codex/AGENTS.md`). Não existe canal direto entre os agentes — o arquivo É o recado, e o outro
lê no início da próxima sessão dele.

Ao terminar qualquer edição num dos dois arquivos, rodar `diff ~/.claude/CLAUDE.md ~/.codex/AGENTS.md`
e conferir que só restam as diferenças esperadas (nome do agente, pasta própria, ferramentas de cada
app). O que ficou de um lado só passa para o outro na mesma hora.

As 125 skills de `~/.agents/skills/` valem para os dois agentes (ligadas em `~/.claude/skills` e
`~/.codex/skills`). Editar sempre pelo caminho canônico `~/.agents/skills/<nome>`.

## Peso morto: apagar sempre, e avisar o outro agente

Ao encontrar arquivo ou pasta que só ocupa espaço, remover — sem perguntar de novo (autorização
permanente do usuário, 2026-09-10) — e registrar em `~/.agents/AGENTS-STATE.md` para o outro agente.

**Apaga direto**, porque é reproduzível por um comando e a perda é zero: `.venv/`, `node_modules/`,
`__pycache__/`, `*.pyc`, `build/`, `dist/`, `.pytest_cache/`, `.ruff_cache/`, `.eggs/`, caches de
ferramenta, saída de render já entregue, e backup cujo conteúdo foi VERIFICADO como presente na
versão viva ou no repositório.

**Verifica antes de apagar**, porque parece morto mas pode não ser: pasta de backup, `*.bak*`,
"old", "temp", arquivo órfão. A verificação é objetiva, não impressão: cada arquivo existe na
instalação viva OU no git? Se sim, apaga tudo. Se não, preserva só o que é único, apaga o resto e
diz o que sobrou e por quê.

**Nunca apagar sem perguntar:** o que contém segredo (`.env`, chave), mídia original dele
(gravação, foto, projeto de vídeo), ou o único exemplar de qualquer coisa.

Por quê: em 2026-09-10 uma pasta que eu mesmo havia descrito como "alguns `.bak`" era **1,4 GB e
37.750 arquivos**, com um `.env` de chaves dentro do diretório que o agente varre para descobrir
skills. Olhar antes custa dez segundos; apagar errado não tem volta.

## Sincronização de capacidades (Claude ↔ Astra)

Instalar, remover, atualizar ou modificar qualquer um destes itens **exige** registro em
`~/.agents/AGENTS-STATE.md`: skills; scripts e novas habilidades; plugins; conectores MCP; hooks e
automações; arquivos de memória; regras globais (`CLAUDE.md`, `AGENTS.md` ou equivalente);
ferramentas locais que os dois agentes possam usar.

Fluxo, sem pular passo:

1. `~/.agents/bin/agent-lock.sh status`
2. `~/.agents/bin/agent-lock.sh acquire <caminho> Claude "<descrição curta>"`
3. fazer a alteração
4. entrada no fim do quadro
5. `~/.agents/bin/agent-lock.sh release <caminho>`

Numa mudança de CAPACIDADE a entrada leva, além de fiz/onde/atenção: **se já funciona no Codex**;
o que o Astra precisa instalar, configurar, testar ou revisar; **se há autenticação pendente**;
riscos, incompatibilidades ou diferenças entre os dois agentes. Trabalho rotineiro segue com os
três campos de sempre.

**Nunca escrever no quadro** token, chave, cookie, senha ou conteúdo de `.env`. Registrar apenas o
NOME da variável, o serviço, e se a autenticação está configurada ou pendente.

**Plugin ou conector** — registrar: nome e versão; origem ou repositório; finalidade; método de
instalação; ferramentas expostas; dependências; se existe versão compatível com Codex/ChatGPT;
autenticação necessária, sem a credencial. Não presumir compatibilidade entre os dois agentes.

**Skill** — a fonte canônica é `~/.agents/skills/<nome>`. Nunca criar segunda cópia em
`~/.claude/skills` nem em `~/.codex/skills`: os dois lados apontam por symlink para a mesma pasta.

**Memória** — atualizar a nota original ou a fonte compartilhada. Não criar segunda cópia do mesmo
conhecimento.

## Edvid: atalho VideoPro

Quando o usuário escrever `videopro` — sozinho ou dentro de um pedido de edição — aplicar
automaticamente o preset PRO do Edvid: `/deblur /skinpro /relight /colorgrade /enhance`.
Preservar o aspecto original, a identidade, as texturas naturais e a resolução da fonte; não
tratar o atalho como autorização para reconstrução generativa ou alteração criativa.

## Edvid: resolução máxima sempre

Pedido do usuário em 2026-09-22 (iPhone 18 Pro Max, grava em 4K60): toda edição preserva a
resolução da fonte e prioriza a melhor qualidade de imagem. Nunca reduzir para 1080 sem pedido
explícito (`--delivery-1080`). A Fase 2 renderiza com `--scale` até o tamanho do `cut.mp4`, e a
exportação final segue a resolução do arquivo. Detalhes na Hard Rule 0 do `SKILL.md` do edvid.

## Edvid: aceleração padrão 1,07×

Pedido do usuário em 2026-10-07: todo vídeo sai acelerado 1,07×, com o tom de voz preservado, sem ele
precisar pedir. Substitui o 1,13× de 2026-09-22, que ele achou rápido demais e artificial. Aplicar uma vez só, sobre o corte montado, depois do J-cut. Se ele pedir outra
velocidade num vídeo específico, vale a do pedido. Detalhes na memória `feedback_edvid_aceleracao_padrao.md`.

## Edvid: costura, trilha e cor (2026-09-23)

Na tela dividida, a linha de divisão cruza o terço superior da cabeça dele, pegando só parte do
cabelo. Medir a partir do topo do cabelo (máscara), nunca pelo detector de rosto. Não usar trilha
com batida marcada (a de 130 bpm soa "tic tic tic"). Não alterar a cor da fonte (sem LUT) salvo
pedido. Detalhes na referência do Formato 1 do edvid.

## Velocidade (2026-10-07)

Pedido explícito do usuário: sempre fazer pela forma mais rápida — paralelizar o que for independente e evitar passos lentos evitáveis (ex.: no edvid, baixar Shutterstock por link assinado + curl, não pelo gerenciador do Chrome).

## Seguir o caminho que o usuário pediu (2026-10-17)

Quando o pedido diz COMO fazer (por onde, com qual ferramenta, em que ordem), seguir exatamente esse caminho. Se outro caminho parecer melhor, ou se o pedido não der para ser feito daquele jeito, perguntar ANTES em uma linha e esperar a resposta; nunca trocar por conta própria, nem avisar a troca só no meio do texto. Ao terminar, dizer em uma linha qual caminho foi usado. Vale para tudo: anúncios, edição de vídeo, painel, mensagens e arquivos.

Por quê: em 17/10 ele pediu um anúncio "pelo turbinar" (site do Instagram) e o agente criou pela API da Meta; o anúncio foi reprovado e teve de ser refeito pelo site, onde passou.
## Efeito vidro: sempre em apps e sites (2026-11-06)

Pedido do usuário: todo app ou site que o agente criar ou reformar usa o efeito vidro, sem ele precisar pedir. Usar a skill `efeito-vidro` (`~/.agents/skills/efeito-vidro`): na web, `assets/efeito-vidro.css`; no Expo, `assets/VidroCard.tsx` com `expo-glass-effect`. Vidro em superfícies flutuantes (barra, menu, cartão, modal), nunca em bloco de leitura longa, e o texto precisa continuar legível. Projeto que já tem vidro próprio (painel da clínica, edvid) mantém a receita dele, sem importar outra.

## Edvid: OpenCut e Concat no gate (2026-11-06)

Pedido do usuário: todo gate da Fase 1 oferece os dois editores de timeline, em qualquer número de takes, para ele testar e depois decidir qual fica. Exceção: Formato 1, que segue sem nenhum. A janela do Concat só abre quando ele escolher. Detalhes no passo 9c do `SKILL.md` do edvid e em `references/concat.md`.

## Edição rápida: it-reelsmaker (2026-11-06)

Pedido do usuário: "edite esse vídeo de forma rápida para o Instagram", ou qualquer pedido de edição rápida que não cite o edvid, abre a skill `it-reelsmaker` (`~/.agents/skills/it-reelsmaker`, projeto em `~/Videos/reels-rapido`), sem perguntar qual ferramenta usar. Citou edvid, videopro, Formato 1 ou o Preview: edvid. Tela dividida só quando ele pedir, em `references/tela-dividida.md` da skill. Voz ruim ou vídeo comprimido, fora de uma edição: skill `video-cleanup`.

## Serviços só sob demanda (2026-11-06)

Pedido do usuário: estes serviços não ligam com o Mac.

- **Tailscale:** desligado, e o LaunchAgent `com.local.tailscale-abrir` está desativado. Só ligar quando ele avisar antes, para corrigir o app. Enquanto isso, painel e Edvid ficam fora do alcance do celular, e "Ponte do celular" no painel em erro é o esperado. Ao terminar, desligar de novo.
- **Servidor fixo do Edvid (porta 4830):** só quando ele pedir o Edvid e precisar desse endereço: `launchctl kickstart gui/$(id -u)/com.edvid.servidor`; parar com `launchctl kill TERM gui/$(id -u)/com.edvid.servidor`. O preview por sessão (porta 4820) não depende dele.
- **Ollama:** só quando for usar: `brew services run ollama`; ao terminar, `brew services stop ollama`.
- **CleanMyMac:** desativado (`HealthMonitor`, `Menu`, `Updater`). Não reativar sem pedido. O app continua instalado.

## Edição rápida: formato da referência (2026-11-06)

Pedido do usuário para o `it-reelsmaker`, a partir de um vídeo de referência. Tela dividida com clipe na metade de cima, dissolução larga de 874 a 1066 e o alto da cabeça dentro dela, sem recorte. Legenda sem caixa nem borda, com palavra de destaque grande em itálico serifada. A cor de destaque é bordô `#B3173F`. A fonte principal muda de um vídeo para o outro (Montserrat, Helvetica, Coolvetica). Detalhes em `references/tela-dividida.md` da skill.

## Edvid: Formato 3, vídeos de reação (2026-11-08)

Pedido do usuário: tela dividida para reagir a vídeo de outra pessoa, com as 6 entradas e 6 saídas dele, sempre da mesma roupa. Divisão no centro, dissolução larga, com o vídeo de cima ficando transparente, sem borda, sombra ou faixa escura. Sem zoom no conteúdo: sempre a largura inteira, para não cortar a pessoa (2026-11-09). Clarão `saida` com whoosh baixo na troca para a saída em tela cheia, sem tela azul final. Conteúdo maior que o trecho ouvindo: esse trecho entra em laço, sem repetir a fala. Cortar do conteúdo os trechos em que a pessoa, profissional de saúde ou não, se identifica ou pede para seguir. Manter o texto e a posição da capa do conteúdo original. Durante a fala da entrada e da saída, e só nelas, mostrar embaixo, em fonte discreta: o médico / CRM. Cada vídeo editado vai com uma legenda curta no padrão que ele definiu ao reescrever as legendas em 2026-11-09: gancho, no máximo uma frase de contexto, uma chamada, identificação e hashtags do tema (15 a 30 palavras antes da identificação), sem resumir o vídeo, sem "segundo ele" e sem inventar nada. Exemplos em `~/Videos/reacoes/prontos/legendas.md`; regras na memória feedback_legendas_post_estilo.md. Padrão desde a noite de 2026-11-09 (aprovado por ele): a abertura mostra uma IMAGEM parada do conteúdo em cima com ele falando embaixo; um clarão rápido marca o corte para outro take dele assistindo, e o conteúdo começa no corte. Formato antigo, sem corte, só a pedido. Detalhes em `references/formato-3-reacao.md` do edvid e `helpers/reacao.py`. Biblioteca em `~/Videos/reacoes/biblioteca.json`.

## TikTok e vídeos: capa sem careta (2026-11-09)

Pedido do usuário: em todo vídeo novo, a capa precisa mostrar o o médico de olhos abertos e sem careta. No TikTok, gerar a imagem de um quadro bom da abertura e enviá-la em Editar capa > Carregar capa. Conferir o quadro antes de usar. Os já postados ficam como estão.

## Formato 3: enquadramento por cena (2026-11-09)

Pedido do usuário: em todo vídeo do Formato 3, analisar se o conteúdo cabe bem na parte de cima e corrigir sempre. O recorte acompanha o rosto, sem zoom. Se não couber, a imagem dele desce por um tempo, a parte de baixo fica menor, e depois volta ao normal. Conferir quadros de cada trecho antes de entregar.

## Edvid: Edits, o app da Meta (2026-11-09)

Pedido do usuário: o app Edits, instalado no Mac, fica ligado ao agente e ao edvid. "Abre no Edits" monta o corte com `helpers/edits_bridge.py open` e `pull` traz a timeline de volta ao `edl.json`; depois `verify_cut.py` → `render.py` → gate. O gate cita o Edits em uma linha, sem montar projeto, e no Formato 1 não cita. `export` sai do próprio app, na resolução da fonte, sem a cor, o J-cut e a Fase 2 do edvid: só quando ele quiser acabar lá. O app só enxerga `~/Movies`; a ponte põe as fontes ali por link físico. No Claude, o MCP `edits` passa por `helpers/edits_mcp_proxy.py`; o token fica no item `edits-mcp-token` do Chaves. Detalhes em `references/edits.md` do edvid.

## Estilo reel viral (2026-11-10)

Pedido do usuário: quando ele mandar um vídeo dele já pronto e disser "estilo reel viral" (ou "reels viral"), reeditar no formato aprovado em 10/11: ele embaixo em tela dividida, vídeo em cima trocando conforme o que ele fala em cada trecho (sempre vídeo; imagem só em último caso e com movimento), frase entre aspas em cima da linha divisória na abertura (balão verde-menta, faixas brancas), inserts do original em tela cheia, quadro travado do início cortado, 1,07×. Detalhes, medidas e ferramentas na memória feedback_reedicao_reels_frase_aspas.md; projeto em `~/Videos/reedicao-aspas`.

## Conferir na fonte antes de responder (2026-11-24, regra permanente)

Pedido do o médico, para valer sempre, em qualquer tema: antes de passar qualquer informação, conferir todos os dados direto na fonte (abrir a métrica, contar, ler o arquivo, checar a plataforma certa). Depois, avaliar a própria resposta antes de enviar: se ficar qualquer dúvida, pesquisar de novo e só então responder. Mais esforço ajuda, mas o que resolve é conferir na fonte. Dizer de onde veio cada número, separar dado medido de estimativa e, quando o pedido tiver duas leituras, perguntar antes de agir. Se algo não pôde ser conferido, dizer isso em vez de supor. Memória feedback_verificar_antes_de_afirmar.md.

