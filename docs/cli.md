# Ferramentas de linha de comando

Quatro CLIs que os dois agentes usam, algumas chamadas automaticamente por hook.

| Ferramenta | Para que serve | Chamada por |
|---|---|---|
| `graphify` | grafo de conhecimento do código; devolve subgrafo no lugar de `grep` bruto | hooks de `PreToolUse` em `Bash\|Grep` e `Read\|Glob` |
| `headroom` | gestão de contexto da sessão | `SessionStart` e antes de `Bash` |
| `agent-reach` | acesso à internet — Jina, yt-dlp, Exa, RSS | sob demanda |
| `yt-dlp` | download de vídeo | sob demanda |

Instaladas em `~/.local/bin`.

**`agent-reach`:** as redes sociais estão desligadas de propósito, porque exigem cookie de sessão da conta — o custo de manter isso funcionando é maior que o benefício, e cookie de sessão em automação é um problema de segurança esperando acontecer.

**`graphify`:** compensa quando o repositório é grande o bastante para que uma busca por texto devolva mais ruído que sinal. Rodar `graphify update .` depois de mexer no código mantém o grafo válido; é só AST, sem custo de API.

## Ambiente

```
ANTHROPIC_BASE_URL=http://127.0.0.1:8787   # gateway local de observabilidade de custo
ENABLE_TOOL_SEARCH=true
```

O `ANTHROPIC_BASE_URL` aponta para um gateway local que mede custo, tokens e latência por requisição sem mudar o comportamento do agente. As skills `caveman-*` no [claude-skills](https://github.com/geovanejunior92-debug/claude-skills) operam em cima disso.
