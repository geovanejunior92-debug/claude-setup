# Conectores MCP

Cerca de 30 servidores MCP ficam disponíveis no ambiente. Eles se dividem em dois grupos com naturezas muito diferentes, e a distinção importa na hora de montar a mesma configuração em outra máquina ou noutro agente.

## Portáveis — existem como arquivo local

Esses são configuração de verdade: dá para copiar, versionar e levar junto.

| Servidor | Comando | Observação |
|---|---|---|
| `manus` | `node ~/.agents/manus-mcp/server.mjs` | servidor próprio contra a API oficial do Manus; a credencial vive num `.env` fora do repo (`MANUS_API_KEY`) |
| `chrome-devtools` | `npx -y chrome-devtools-mcp@latest` | controle do Chrome para depuração |

## Não portáveis — autenticam contra a conta, não contra a máquina

Os conectores da conta claude.ai fazem OAuth contra a conta Anthropic. **Não existe arquivo local para copiar.** Estar ativo num agente não conecta nada do outro lado: cada um precisa ser adicionado pelo próprio caminho, com credencial própria, quando existir equivalente.

Ativos hoje: Slack · Metricool · Windsor.ai (350+ conectores de anúncio e analytics) · Meta Ads · Kairogen · Higgsfield · Vibiz · Lovable · MCP Registry · Scheduled Tasks · Consensus.

Pacotes de plugin, cada um com seus servidores: `bio-research` (bioRxiv, ClinicalTrials.gov, ChEMBL, PubMed, Open Targets) · `engineering` · `marketing` · `small-business` · `canva` · `porter-metrics` · `pdf-viewer` · `desktop-commander`.

## Estado real, não estado presumido

Um conector listado não é um conector funcionando. No levantamento de 2026-09-11:

- **28 servidores aguardando autorização OAuth** — entre eles GitHub, Linear, Notion, Figma, Slack, Stripe, HubSpot, Canva. Aparecem na lista, não respondem a chamada.
- **`desktop-commander` falhando ao conectar** (conexão fechada) — falha de conexão, não ausência de configuração.

Vale checar antes de contar com qualquer um deles numa automação.

## Credenciais

Nenhuma chave está neste repositório, e nenhuma deve entrar. A regra que uso no quadro entre agentes vale aqui: registrar o **nome** da variável, o serviço e se a autenticação está configurada ou pendente — nunca o valor.
