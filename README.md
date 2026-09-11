# claude-setup

O ambiente em volta das skills: plugins, conectores MCP, hooks, CLIs e as regras globais que fazem **Claude Code e Codex trabalharem na mesma máquina sem escrever um por cima do outro**.

Duas ferramentas diferentes, dois processos que não se enxergam, os mesmos arquivos. A parte interessante deste repositório não é a lista de plugins — é o protocolo de coordenação entre agentes que está em [`config/CLAUDE.md`](config/CLAUDE.md) e [`bin/agent-lock.sh`](bin/agent-lock.sh).

## O problema que isso resolve

Dois agentes editando `~/.agents/skills/` ao mesmo tempo perdem trabalho em silêncio: um salva, o outro salva por cima, e ninguém percebe até faltar alguma coisa. Não existe canal direto entre eles. A solução foi tratar o disco como o canal.

**Lock de exclusão mútua** — `agent-lock.sh` usa `mkdir` (atômico no POSIX) como primitiva. Sem dependência, sem daemon, TTL de 45 min para que sessão morta não trave o outro indefinidamente:

```bash
./bin/agent-lock.sh status
./bin/agent-lock.sh acquire ~/.agents/skills Claude "editando a skill de vídeo"
# ... trabalho ...
./bin/agent-lock.sh release ~/.agents/skills
```

**Quadro compartilhado** — todo acontecimento relevante vira uma entrada em `AGENTS-STATE.md`, em formato fixo: *fiz / onde / atenção*. Só append, nunca reescrita, porque o outro agente pode estar escrevendo no mesmo instante. Cada agente lê as últimas entradas no início da sessão dele. O arquivo É o recado.

**Regra nova vale para os dois** — uma instrução dada a um agente é escrita nos dois arquivos de instrução (`CLAUDE.md` e `AGENTS.md`) e anunciada no quadro. Assimetria entre os dois arquivos é bug, não preferência.

## Conteúdo

```
config/CLAUDE.md        regras globais do Claude Code
config/AGENTS.md        as mesmas regras do lado Codex — diferem só no nome do agente
config/settings.json    hooks, plugins habilitados, variáveis de ambiente
bin/agent-lock.sh       exclusão mútua entre agentes, atômica via mkdir
hooks/skill-sync.sh     commit + push de uma skill no fim da sessão, com trava de segredo
docs/LEARNINGS.md       armadilhas já pagas, para não repetir
docs/conectores-mcp.md  os ~30 conectores MCP e quais são portáveis
docs/plugins.md         plugins e marketplaces
docs/cli.md             ferramentas de linha de comando do ambiente
```

## Hooks

| Evento | O que dispara |
|---|---|
| `SessionStart` | injeta o índice do cofre de memória de longo prazo no contexto, antes de qualquer tarefa |
| `SessionStart` (startup/resume) | `headroom init hook ensure` — gestão de contexto |
| `PreToolUse` em `Bash` | `headroom init hook ensure` |
| `PreToolUse` em `Bash\|Grep` | `graphify hook-guard search` — troca busca bruta por subgrafo |
| `PreToolUse` em `Read\|Glob` | `graphify hook-guard read` |
| `Stop` / `SubagentStop` | notificação remota |
| `SessionEnd` | `skill-sync.sh` — comita e envia a skill de vídeo |

**Armadilha registrada:** hook de `Stop` que devolve `additionalContext` entra em **loop infinito** — a resposta forçada termina em `Stop` de novo, que força outra resposta. Custou uma sessão inteira para descobrir ao vivo. Está em [`docs/LEARNINGS.md`](docs/LEARNINGS.md) com mais algumas.

O `skill-sync.sh` não é `git push` com laço: ele respeita o lock do outro agente, **aborta se `.env`, `.key`, `.pem` ou `.bak` aparecer no stage**, e nunca usa force-push. Um hook que empurra para repositório real precisa ser mais covarde que o humano.

## Instalação

```bash
git clone https://github.com/geovanejunior92-debug/claude-setup.git
cd claude-setup
cp config/CLAUDE.md ~/.claude/CLAUDE.md
cp config/AGENTS.md ~/.codex/AGENTS.md
cp config/settings.json ~/.claude/settings.json   # revise os caminhos antes
mkdir -p ~/.agents/bin && cp bin/agent-lock.sh ~/.agents/bin/
```

Os caminhos absolutos viraram `$HOME` na publicação — `settings.json` precisa de revisão antes de valer. Hooks que apontam para binário inexistente falham calados.

## Ordem que funciona numa máquina nova

Cada passo depende do anterior:

1. [`claude-skills`](https://github.com/geovanejunior92-debug/claude-skills) inteiro — é a fonte
2. symlinks das skills em `~/.claude/skills/` e `~/.codex/skills/`
3. `AGENTS-STATE.md`, `LEARNINGS.md`, `bin/agent-lock.sh`
4. [`claude-memory`](https://github.com/geovanejunior92-debug/claude-memory) e o symlink que o Codex usa
5. `CLAUDE.md` e `AGENTS.md`
6. hooks — `~/.claude/settings.json` e `~/.codex/hooks.json`
7. CLIs (`docs/cli.md`)
8. conectores MCP (`docs/conectores-mcp.md`)
9. plugins (`docs/plugins.md`)

## Repositórios relacionados

- [claude-skills](https://github.com/geovanejunior92-debug/claude-skills) — as 124 skills
- [claude-memory](https://github.com/geovanejunior92-debug/claude-memory) — memória persistente entre sessões e entre agentes
