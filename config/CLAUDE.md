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

## Edvid: sincronização permanente com GitHub

Preferência explícita do usuário em 2026-09-10: sempre que houver atualização ou alteração no edvid, atualizar também o repositório privado `<seu-usuario>/edvid` (https://github.com/<seu-usuario>/edvid). Ao concluir alterações autorizadas na instalação compartilhada `$HOME/.agents/skills/edvid`, verificar diferenças, preparar commit e enviar ao GitHub, sem pedir novamente autorização para essa sincronização rotineira. O Codex usa um link para essa mesma instalação.

Nunca enviar `.env`, chaves, tokens, dependências instaladas, caches, backups ou vídeos do usuário. Conferir os arquivos e possíveis segredos antes do commit. Preservar as personalizações e o link `.claude/skills/edvid` do repositório. Não sobrescrever mudanças remotas nem usar force-push: se houver divergência, conciliar quando inequívoco ou informar o bloqueio. Manter o repositório privado. Se a sincronização falhar, informar; não declarar que está atualizado sem verificar o envio.

O envio deve ocorrer no mesmo trabalho quando o agente realizar a alteração. Alterações realizadas por outros aplicativos são cobertas pela automação periódica, sujeita à disponibilidade do aplicativo e permissões.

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
