# Plugins

| Plugin | Versão | Marketplace | O que faz |
|---|---|---|---|
| `claude-mem` | 13.15.0 | [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem) | memória de sessão com busca; worker HTTP local na porta 37701 |
| `code-review` | 1.0.0 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | revisão de diff por dimensão, com passo de verificação |

Marketplaces registrados: `claude-plugins-official` (40 plugins disponíveis, 2 instalados) e `thedotmack`, este com auto-update ligado.

## Divergência que já causou confusão

O `claude-mem` **não está compartilhado entre os dois agentes**, ao contrário do que a documentação interna afirmava. Claude roda 13.15.0 contra `~/.claude-mem/claude-mem.db`; o Codex tem instalação própria na 13.24.5, com banco separado.

Bancos separados e versões divergentes significam que **um agente não enxerga a sessão que o outro gravou**. Se a sua configuração depende disso, verifique em vez de confiar na afirmação — foi exatamente assim que o erro apareceu.

A memória que de fato atravessa os dois é a explícita, em arquivo: [claude-memory](https://github.com/geovanejunior92-debug/claude-memory).
