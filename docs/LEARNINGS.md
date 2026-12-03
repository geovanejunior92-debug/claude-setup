# Aprendizado compartilhado

O que qualquer agente descobriu e que serve para tarefas futuras — **de absolutamente tudo**, não só edvid: ferramentas, armadilhas do sistema, APIs, jeitos que funcionaram e jeitos que falharam.

Claude e Astra leem e escrevem aqui. Só append, nunca reescrever entrada alheia.

## O que entra

Descoberta que você gostaria de ter sabido antes de começar. Armadilha que custou tempo. Comando que resolveu algo difícil. Limite real de uma ferramenta. Suposição que se provou falsa.

## O que não entra

Preferência pessoal do usuário (vai para o Segundo Cérebro). O que você acabou de fazer (vai para `AGENTS-STATE.md`). Detalhe que só vale dentro de uma conversa.

## Formato

```
### <título curto> — AAAA-MM-DD, <agente>
**Contexto:** onde isso apareceu.
**Descoberta:** o fato, com evidência.
**Aplicação:** o que fazer por causa disso.
```

---

### `git reset --soft` não atualiza o `.gitignore` do disco — 2026-09-10, Astra
**Contexto:** conectar um diretório existente a um repositório remoto já populado.
**Descoberta:** nem `reset --soft` nem `reset` (mixed) tocam a árvore de trabalho. O `.gitignore` do disco continua o antigo, mesmo com HEAD e index já apontando para o remoto. Um `add -A` logo em seguida usa as regras VELHAS e pode versionar o que o remoto já ignorava.
**Aplicação:** depois do reset, aplicar explicitamente (`git checkout -- .gitignore`) e conferir com `git check-ignore -v <arquivo>`, que responde pelo arquivo real, antes de qualquer `add`.

### `lut_thumbs.py` sair com 0 não prova que o usuário vê as miniaturas — 2026-08-16, Claude
**Contexto:** picker de LUT do preview da edvid aparecendo com 33 cartões em branco.
**Descoberta:** geração e entrega falham de forma independente. O gerador reportava sucesso todas as vezes enquanto o navegador não mostrava nada.
**Aplicação:** validar a cadeia inteira até o consumidor (`check_luts.py`: o `.cube` parseia, o `lut3d` aplica, o JPEG decodifica, o servidor serve). Vale como princípio geral: sucesso do produtor não é prova de entrega.

### Hook de `Stop` com `additionalContext` entra em loop infinito — 2026-08-15, Claude
**Contexto:** tentativa de forçar registro automático de memória a cada resposta no Claude Code.
**Descoberta:** `additionalContext` no evento `Stop` força uma nova resposta, que termina em `Stop` de novo. O loop aconteceu ao vivo.
**Aplicação:** para agir no fim do trabalho, usar `SessionEnd`, que dispara uma vez e não realimenta o modelo. `Stop` só para efeito colateral que não devolve contexto (notificação, por exemplo).

### Permissão de Arquivos e Pastas no macOS falha em silêncio, e o toggle mente — 2026-08, Claude
**Contexto:** preview da edvid abrindo vazio para sempre.
**Descoberta:** sem acesso concedido, escrever em `~/Documents`, `~/Desktop`, `~/Downloads` ou iCloud dá `PermissionError [Errno 1]`, e a interface fica esperando um arquivo que nunca chega. Quando o usuário jura que a permissão está ligada, o cache da permissão está velho: o botão aparece ligado e o sistema continua negando.
**Aplicação:** ler a saída do processo em vez de renderizar de novo. Se a permissão "já está ligada", a solução é reiniciar o Mac — nada dentro de Ajustes resolve.

### Dois agentes na mesma pasta: `add -A` varre o trabalho do outro — 2026-09-10, Claude
**Contexto:** Claude editando `SKILL.md` às 21:15 enquanto o Astra commitava o mesmo diretório às 21:16.
**Descoberta:** `git add -A` não distingue autoria. A edição do Claude entrou no commit do Astra, misturada a uma feature inteira. Saiu certo por sorte; podia ter subido trabalho pela metade.
**Aplicação:** pegar lock antes de mexer em recurso compartilhado (`~/.agents/bin/agent-lock.sh`), e preferir `git add <caminhos>` ao `add -A` quando outro agente puder estar ativo.

### `.git/info/exclude` não viaja com o clone — 2026-09-10, Claude
**Contexto:** `graphify-out/` (90 arquivos de cache) ficou fora do repositório da edvid.
**Descoberta:** ficou de fora por estar em `.git/info/exclude`, que é local e não versionado. Em outra máquina, ou se o arquivo for recriado, um `add -A` varre o cache todo para dentro.
**Aplicação:** regra que deve valer para todo mundo vai no `.gitignore` versionado. `info/exclude` só para o que é particular daquela cópia.

### Substituição cega de nome de agente quebra caminho — 2026-09-10, Claude
**Contexto:** seis skills divergiam entre a cópia do Claude e a compartilhada.
**Descoberta:** a divergência inteira era um find-replace de `Claude`→`Codex` e `CLAUDE.md`→`AGENTS.md`. Ele não parou no texto: virou `Codex Code` no meio de uma frase e trocou CAMINHOS reais em `task-observer` (`~/.Codex/projects/`, `.Codex/worktrees/`) — diretórios que não existem. O Codex teria criado um segundo log de observações, partindo as 47 entradas em dois.
**Aplicação:** portar skill entre agentes é reescrever para NEUTRO (`CLAUDE.md / AGENTS.md`, "the host agent"), nunca substituir um nome pelo outro. Caminho de dado compartilhado fica FIXADO no texto da skill, nunca derivado do agente.

### Transdutor ASR comprime a pausa — e nada denuncia — 2026-09-10, Claude
**Contexto:** portar o Parakeet TDT (ONNX/sherpa-onnx) para substituir o WhisperX na transcricao.
**Descoberta:** dois modos de falha silenciosa no mesmo dia. (1) O export marca inicio de palavra com ESPACO a esquerda, nao com o '▁' do padrao NeMo: checando so o '▁', o pedaco inteiro virava UMA palavra — e o TEXTO saia perfeito, so o tempo por palavra estava perdido. (2) O transdutor so emite token quando ha fala, entao a linha do tempo devolvida e a do audio SEM as pausas: a maior lacuna entre palavras deu 0,72 s em 3,8 min de fala com pausas de varios segundos, e a segmentacao por frase colapsou de dezenas para 3. Corrigido devolvendo a duracao de cada silencio acustico medido.
**Aplicação:** ao trocar motor de ASR, validar TEMPO separado de TEXTO — texto correto nao prova alinhamento. E validar ponta a ponta no consumidor real (aqui, `pack_transcripts.py`), nao so no JSON: o schema do pipeline exigia `type: word`/`spacing` e o JSON "certo" rendia zero frase.

### "Dentro da regiao de fala" precisa de linha de base — 2026-09-10, Claude
**Contexto:** validar se os tempos de palavra de um ASR novo servem para decidir corte.
**Descoberta:** 88-91% dos inicios caindo dentro de regiao de fala real PARECE otimo — ate calcular que a fala ocupa 80,8% do arquivo, entao o acaso ja acerta 80,8%. A metrica sozinha esconde que o ganho real era de 7,6 pontos, contra 12 do motor que ja estava em uso.
**Aplicação:** toda metrica de acerto contra intervalo precisa da fracao que o intervalo ocupa. Sem a linha de base, um numero alto vira argumento para trocar um componente por outro pior.

### Lock que confunde "falhou" com "ocupado" — 2026-09-10, Claude
**Contexto:** o outro agente nao conseguia registrar nada no quadro; o acquire dizia OCUPADO e o status dizia que nao havia lock.
**Descoberta:** `mkdir` atomico distingue "ja existe" de "falhou", mas so pelo codigo de erro — tratar qualquer falha como "ja existe" transforma erro de PERMISSAO em ocupacao inexistente. Num sandbox sem escrita, o mecanismo inteiro mente e o agente fica paralisado sem saber por que.
**Aplicação:** em primitiva de exclusao mutua, a falha de escrita e uma classe SEPARADA da contencao, com codigo de saida proprio e mensagem que diga "isto nao e ocupacao". E testar o caminho sem permissao, nao so o caminho feliz.

### Depois do corte limpo, nao existe silencio para quebrar frase — 2026-09-10, Claude
**Contexto:** gerar carrossel a partir de um `cut.mp4` ja aprovado.
**Descoberta:** reaproveitei a quebra por silencio >= 0,5 s que o `pack_transcripts.py` usa, e sai 2 frases para um video de 53 s. O motivo e obvio depois de visto: a Fase 1 existe justamente para REMOVER silencio. No corte havia UMA pausa >= 0,5 s. A heuristica certa na fonte bruta e a errada na saida.
**Aplicação:** heuristica herdada carrega a premissa do lugar onde nasceu. Ao reusar uma em outro ponto do pipeline, checar se a premissa ainda vale — aqui, quebrar por pontuacao com o silencio so como desempate.

### Gate que le o que o renderizador registrou, em vez de reconhecer — 2026-09-10, Claude
**Contexto:** checar contraste e sobreposicao de texto com rosto numa imagem gerada.
**Descoberta:** reconhecer texto na imagem renderizada e caro, aproximado, e erra mais justamente sobre FOTO — que e exatamente onde o problema de contraste acontece. Fazer o renderizador emitir um sidecar com cada caixa desenhada (posicao, tamanho, cor, se tem contorno) torna a checagem exata e trivial.
**Aplicação:** quando o produtor e o verificador sao seus, passe estado entre eles em vez de reconstruir por analise. So recorra a reconhecimento quando o artefato vier de fora — e diga que a checagem e mais fraca nesse caso.

### `grep -c` conta linha, e token curto precisa de fronteira — 2026-09-11, Claude
**Contexto:** medir quais funcoes uma aula em video cobre, contando termos na transcricao.
**Descoberta:** dois erros somados produziram um fato inventado que foi parar num documento publicado. `grep -c` conta LINHAS que casam, nao ocorrencias — e a transcricao tem linhas enormes, entao o numero saiu deslocado. E sem `\b`, o token curto "lut" casou dentro de "absoLUTamente": reportei 46 mencoes a LUT num arquivo onde a palavra aparece ZERO vez, e conclui que o app fazia correcao de cor. O app tem 0 arquivos `.cube`.
**Aplicação:** para contar ocorrencias use `grep -o ... | wc -l`, nunca `-c`. Para token de 3-4 letras, sempre `\b`. E confirme a conclusao numa segunda fonte independente — aqui, o binario do app diria em 10 segundos o que a contagem na transcricao disse errado.

- 2026-09-11, Astra: ao embutir um editor existente, usar o diretório do projeto por requisição nas APIs de recuperação; um diretório global de Application Support quebra a recuperação e alterá-lo globalmente causa corrida entre projetos. Erros de limpeza de saída parcial devem virar diagnóstico, nunca encerrar o único worker da fila. Em CSS, `[hidden] { display:none!important }` evita que regras display:grid/flex mantenham estados vazios ocupando espaço.

- 2026-09-11 Astra: render.py altera o EDL durante o render (snapping/J-cut/duração). O Studio deve publicar o EDL do staging que verify_cut aprovou, não a proposta original; medir FPS no MP4 evita drift no preview.

- 2026-09-11 Astra: FFmpeg instalado neste Mac não tem drawtext/libass; acabamento Studio rasteriza texto via Pillow/Poppins antes da composição. alimiter tem level=true por padrão e sobe o mix ~1dB: usar level=false e compensar latência. Verificar render real com camadas, não só comando sem overlays.

### O runtime que inicia `npx` pode não ser o runtime que executa o pacote — 2026-09-11, Astra
**Contexto:** ativação do `chrome-devtools-mcp` documentado no repositório `claude-setup`.
**Descoberta:** o comando `npx -y chrome-devtools-mcp@latest` iniciou com o Node 20.12.2 disponível no PATH e o pacote recusou a versão, pois exige Node 20.19.0 ou mais recente. Chamar o `npx-cli.js` com Node 24 não resolveu: o subprocesso do pacote ainda encontrou o Node antigo no PATH. A instalação declarativa do pacote e a execução direta do entrypoint com Node 24.19.0 eliminaram a ambiguidade; o health check MCP passou.
**Aplicação:** para servidores MCP e outros processos persistentes, não confie no runtime do wrapper. Instale uma versão fixada, execute o entrypoint com o binário compatível explícito e valide a conexão final depois de atualizar a configuração.

### Hook habilitado no arquivo ainda pode estar inativo por falta de confiança — 2026-09-11, Astra
**Contexto:** espelhamento de hooks do Claude para o Codex durante a instalação de um ambiente compartilhado.
**Descoberta:** `hooks/list` mostrou `enabled=true` e `trustStatus=untrusted` para todos os hooks importados; a presença no JSON não significava execução. Depois de confiar pelo gerenciador, ficaram `trusted`. O Codex também limita `SessionEnd` a três segundos e força esse evento a ser síncrono, mesmo quando o JSON pede `async`; um sync com rede não cabe com segurança nesse prazo.
**Aplicação:** após instalar ou editar hooks, ler o estado efetivo e exigir simultaneamente `enabled=true` e `trustStatus=trusted`. Para trabalho de fim de sessão potencialmente demorado, use um despachante rápido que entregue a tarefa a um processo desacoplado e valide tanto o tempo do despachante quanto o efeito do worker.

### Persistir um pedido não equivale a despachar o trabalho — 2026-09-11, Astra
**Contexto:** o Edvid web aceitava o upload e gravava um pedido de corte, mas o usuário via o projeto parado porque nenhum processo assumia a execução.
**Descoberta:** uma interface que promete iniciar processamento precisa ligar a persistência a uma fila observável. Para sobreviver a resposta perdida, recarga, reinício e duas instâncias simultâneas, o fluxo também precisa de chave de idempotência persistida no navegador, claim atômico durável no servidor e revalidação do estado sob o mesmo lock da mutação final.
**Aplicação:** em qualquer ação assíncrona, modele explicitamente `persistir → reivindicar → executar → publicar`; mostre os estados intermediários, retome pedidos ativos após reinício e nunca transforme um estado final novamente em ativo.

### Wiring de interface pode renderizar antes do primeiro poll — 2026-09-12, Astra
**Contexto:** inspeção visual do novo shell web do Edvid em um projeto realista.
**Descoberta:** o `ResizeObserver` e a sincronização inicial das gavetas chamavam `renderAll()` antes de `api/state` preencher `S.style`. A tela se recuperava no poll seguinte, mas o primeiro ciclo lançava exceção ao ler `S.style.image`; testes de marcação e estado final não percebiam. A inspeção do console em uma aba nova revelou o erro.
**Aplicação:** toda função de apresentação alcançável por wiring de carga/resize deve aceitar estado ainda vazio. Além dos testes de resultado, abrir uma aba nova e exigir console limpo — recarregar uma aba com logs antigos não distingue regressão de resíduo.

### Aplicação web local não se entrega pelo arquivo HTML — 2026-09-12, Astra
**Contexto:** o Edvid web foi aberto por `file://.../assets/preview/projects.html` e apareceu como tela branca, embora o layout estivesse funcionando no servidor local.
**Descoberta:** quando a interface usa caminhos absolutos e APIs locais, o arquivo-fonte sozinho não é o produto. Uma validação em servidor temporário também não basta se a aba final ficar sem uma instância viva por trás.
**Aplicação:** antes de entregar uma interface web local, confirmar o processo real, o esquema `http://`, o carregamento visível e a persistência da aba. Não apontar o usuário para o HTML interno.

### Estado compartilhado não é descoberta compartilhada — 2026-09-12, Astra
**Contexto:** auditoria conjunta do Edvid web e do Studio depois do alinhamento visual.
**Descoberta:** os dois clientes podem compartilhar identificadores e flags de projeto e ainda apresentar bibliotecas diferentes quando cada um depende de um registro de pastas próprio. Ao vivo, o web listou 9 projetos enquanto o Studio mostrou a biblioteca vazia até adicionar uma pasta.
**Aplicação:** ao prometer uma biblioteca unificada, validar descoberta, cadastro e atualização dos projetos nos dois clientes a partir do mesmo estado inicial; não considerar paridade apenas porque as mutações usam o mesmo formato de dados.

### Limite do conector não é limite do fluxo — 2026-09-12, Astra
**Contexto:** verificação da integração Shutterstock no Edvid.
**Descoberta:** o conector pesquisa e mostra prévias, mas ser somente leitura não impede o agente de concluir o download licenciado numa segunda superfície já autorizada, o site autenticado. Confundir ferramenta com workflow devolveu ao usuário uma tarefa que ele já havia delegado.
**Aplicação:** descrever integrações por etapa e superfície, com autorização e gate próprios. Neste caso: acervo local primeiro; busca/prévia pelo conector; download pelo site; pausa apenas diante de cobrança extra ou licença ambígua.

### Um pacote pode trazer o fonte corrigido e o bundle executável defeituoso — 2026-09-12, Astra
**Contexto:** integração do OmniRoute 3.8.50 com o provedor local `codex-app-server` para usar a assinatura ChatGPT sem repetir o token OAuth.
**Descoberta:** o fonte de `open-sse/executors/index.ts` precisava criar `CodexAppServerExecutor` com a fábrica WebSocket, mas o Next standalone distribuído registrava o executor com opções vazias. Editar só o TypeScript não mudou o processo em execução, porque o servidor carrega chunks pré-compilados e o pacote npm não inclui a árvore `app/` necessária para recompilar. O chunk efetivamente usado por `/v1/responses` foi identificado a partir do manifesto da rota, corrigido com backup e validado depois de reiniciar o serviço.
**Aplicação:** em instalações empacotadas, confirmar qual artefato o processo realmente carrega. Trace a rota até seus chunks, compare fonte e bundle e valide a correção no endpoint real; registre também que reinstalações podem sobrescrever o patch.

### Passthrough nativo pode excluir justamente a compressão desejada — 2026-09-12, Astra
**Contexto:** o OmniRoute funcionava com o provedor OAuth direto `codex`, mas o cabeçalho informava compressão desligada no endpoint Responses.
**Descoberta:** o caminho nativo do Codex é deliberadamente excluído da compressão. O provedor `codex-app-server` mantém a autenticação dentro do próprio Codex e passa pelo pipeline de compressão; no teste de ponta a ponta, o Codex respondeu corretamente e a telemetria marcou `stacked`.
**Aplicação:** não validar roteadores apenas por HTTP 200. Verifique também o caminho de execução, o provedor escolhido e a telemetria de compressão. Quando assinatura e economia precisarem coexistir, prefira uma ponte local autenticada pelo cliente oficial, desde que o contrato de uso permita, em vez de repetir tokens OAuth diretamente no roteador.
### 2026-09-14 — MCP: valide o transporte real, não apenas a configuração documentada

Um servidor pode documentar uma entrada stdio enquanto seu entrypoint força SSE. A configuração parece correta e o processo até sobe, mas o cliente MCP nunca conclui o handshake. Antes de registrar um MCP de terceiros, abra o entrypoint e faça uma sessão cliente real (`initialize` + `list_tools`). Quando o objeto FastMCP estiver correto, mas o entrypoint escolher o transporte errado, invoque o objeto diretamente com o transporte compatível, fixando também o runtime e a versão instalados.

- 2026-09-14 (Claude) — Para diagnosticar OAuth de MCP remoto, teste o endpoint de registro dinâmico (DCR) com **POST** e um corpo JSON válido. O `GET` costuma dar 404 mesmo com o registro funcionando e leva a concluir "servidor quebrado". Confira também se a URL configurada bate com o `resource` do `/.well-known/oauth-protected-resource`.
### 2026-09-14 — API key Bearer de MCP remoto sem segredo no config
Para um MCP HTTP do Codex que recebe API key por Bearer, `http_headers_helper` pode apontar para um helper local que lê o segredo do Chaves do macOS e imprime somente o JSON de cabeçalhos. Isso evita gravar a chave em `config.toml`. O health check deve executar no mesmo contexto do cliente: um subprocesso sandboxed pode não enxergar o Chaves e produzir falso negativo, enquanto o Codex desktop normal consegue ler o item.

- 2026-10-14 (Claude) Ghidra no Apple Silicon: o zip oficial não inclui o descompilador nativo para Mac. Compila em segundos: `cd $GHIDRA/Ghidra/Features/Decompiler/src/decompile/cpp && make ghidra_opt ARCH_TYPE="-arch arm64" OSDIR=mac_arm_64 ADDITIONAL_FLAGS="-w"` e copiar `ghidra_opt` para `os/mac_arm_64/decompile`. Na config de MCP, usar JAVA_HOME pelo caminho `/opt/homebrew/opt/...` (o setup do REA grava o caminho do Cellar, que quebra no próximo `brew upgrade`).
- 2026-10-14: Remotion (template shortform) renderiza em full range bt470bg; converter com o filtro colorspace (iall=bt601-6-625, irange=pc, range=tv) ou corrigir na origem. 'Esmagado/estourado 100%' no qc_final é sinal disso, não da cena.
- 2026-10-17: LaunchAgent não consegue ler/rodar scripts dentro de ~/Documents (proteção de privacidade do macOS → exit 127). Colocar scripts de LaunchAgent em ~/.local/bin ou ~/Library/Application Support.

- 2026-10-17 (Claude): chrome-devtools-mcp sem --browserUrl lança um Chrome próprio por sessão no perfil ~/.cache/chrome-devtools-mcp/chrome-profile; com várias sessões/tarefas agendadas, a primeira prende o perfil e as outras falham. Solução: um Chrome fixo com --remote-debugging-port=9222 (perfil não padrão, permitido no Chrome 136+) via LaunchAgent e o MCP com --browserUrl http://127.0.0.1:9222.

- 2026-10-17 (Claude): o Browser pane do app do Claude bloqueia microfone/câmera e responde false a confirm()/prompt(). Página que precisa de diálogo deve usar <dialog> próprio; captura de áudio só em navegador de verdade.

## osascript sem permissão de Acessibilidade (2026-10-17)
Colar credencial do Chaves via clipboard + `keystroke "v" using command down` falha com erro 1002 ("osascript não tem permissão para acionar teclas"). `System Events` consegue LER processos (frontmost, unix id), mas não enviar teclas. Até alguém liberar Ajustes do Sistema › Privacidade e Segurança › Acessibilidade, preenchimento de formulário tem de ser por CDP (chrome-devtools fill/fill_form).

## edvid: --stabilize derruba a resolucao (2026-10-17)
`helpers/stabilize.py` escreve o cache estabilizado numa "delivery" fixa de 1920x1080 e descarta
a matriz de rotacao. Fonte 4K60 vertical do iPhone (3840x2160 com rotation=-90) volta como
1920x1080 deitado, e `render.py --stabilize` entrega isso sem nenhum gate reclamar — a Hard Rule 0
(resolucao da fonte e sagrada, 2026-09-22) e mais nova que o helper (2026-09-01). Conferir
sempre `ffprobe` do cut.mp4 depois de um render com --stabilize.

- 2026-10-17 (Claude): quando o MCP chrome-devtools da sessão diz "browser is already running", dá para dirigir o Chrome da automação direto pelo CDP: PUT http://127.0.0.1:9222/json/new?<url> e WebSocket em webSocketDebuggerUrl (Runtime.evaluate, Input.dispatchMouseEvent, Page.captureScreenshot). Screenshot sai em 2x: coordenada CSS = pixel/2.

## VoiceStudio: instalar sem cair em licença não comercial nem em 2º ambiente (2026-11-06)
- O modelo padrão do VoiceStudio (OmniVoice) é CC-BY-NC; "AGPL permite uso comercial" vale para o app, não para os pesos. Conferir `backend/config/model_licenses.json` antes de escolher o motor.
- O app Electron só se liga a um backend já no ar; aberto com a porta 3900 livre, começa sozinho a montar o próprio ambiente Python em `Application Support/VoiceStudio/runtime`. Subir o backend antes (`vs.py open`).
- `gh repo view --json visibility` em toda sincronização: "repo privado" numa nota não prova que continua privado.

## Browser pane: screenshot depois de reload ou scroll pode vir velho (2026-11-06)
- A captura logo depois de reload ou scroll veio vazia ou com o estado anterior, com o DOM já certo. Antes de concluir que algo não renderizou, ler o DOM (classes, textos) e tirar um segundo screenshot sozinho; só então mexer no código.
- 2026-11-06 | `pkill -f "<texto>"` também mata o shell que o agente usou para rodar o comando, porque a linha dele contém o mesmo texto: a checagem inteira caiu junto. Encerrar pelo PID ou com `pkill -x`.
- 2026-11-06 10:44 | .venv dentro de ~/Documents com iCloud Desktop & Documents pode virar dataless; no boot o Python falha com "OSError: [Errno 11] Resource deadlock avoided" em site.py. Conferir com `ls -lO`. Serviço de login deve ter a venv fora da pasta sincronizada.
- 2026-11-06 10:57 | plutil -replace em índice de array (ProgramArguments.0) INSERE em vez de substituir: conferir com plutil -p depois de editar plist. Grep recursivo em pasta do iCloud trava ao baixar arquivos dataless; para saber o estado sem ler conteúdo, usar ls -lO.

## MCP remoto: dois falsos sinais na verificação (2026-11-06)
- OAuth: o metadata pode anunciar registro dinâmico e PKCE, e o endpoint publicado responder 404 no POST real. Discovery não prova login: tentar o registro e a autorização pelo próprio cliente final. Na falha, anotar método, endpoint e status HTTP (sem tokens) e ver se há CIMD ou cliente pré-registrado.
- Chaves: helper que diz "item não existe" dentro de sandbox pode só não alcançar o cofre. Antes de regravar a chave ou pedi-la de novo, repetir a leitura no contexto do cliente final e separar "item ausente" de "cofre inacessível".
- 2026-11-06 | agent-lock.sh não vê trava de pasta-mãe: pegar lock de um arquivo dentro de pasta travada por outra sessão responde OK. Antes de editar, conferir `status` também pelos caminhos-pai.
- 2026-11-09 | Instagram web: em post que tem ou teve anúncio (mesmo pausado ou com conjunto encerrado), "Editar > Concluir" fecha sem erro e não salva a legenda. Conferir sempre o texto inteiro depois de recarregar, nunca só o início.
- 2026-11-09 (Claude): Meta Business Suite > Criar reel > Miniatura > "Carregar imagem": o upload_file do chrome-devtools falha ("clicking did not trigger a file chooser"). Solução: no evaluate, sobrescrever HTMLInputElement.prototype.click para guardar o input type=file em window.__fi sem abrir, clicar o link, anexar __fi ao body visível com aria-label, tirar snapshot e usar upload_file nesse uid. A legenda some ao voltar da etapa Compartilhar; colar a legenda por último. Hora: focar "horas" e digitar só 2 dígitos, depois focar "minutos" (digitar 4 de uma vez embaralha). TikTok Studio: rascunho restaurado ("Continuar") dá "Algo deu errado" e ainda assim agenda: descartar e subir de novo.
- 2026-11-10 (Claude): Business Suite > Criar reel: legenda colada com ClipboardEvent sintético aparece na tela mas NÃO é salva (o reel sai sem texto). Digitar com teclas reais (type_text) e conferir a coluna "Título" em Programados. Para corrigir agendado: abrir o post na lista (painel lateral) > menu "..." > Editar reel > digitar > Avançar > Programar (o aviso "sair sem salvar" que aparece depois pode ser cancelado; o texto já foi salvo). Reel já publicado: "Editar reel" fica desativado no Business Suite e a edição no instagram.com fecha sem salvar; só pelo app.
- 2026-11-10 (Claude): Business Suite > Criar reel: a Miniatura ("Carregar imagem" > link azul "Carregar imagem") fica na etapa Criar, abaixo da legenda, e só aparece depois do upload do vídeo; a etapa Editar é bloqueada para Instagram. Mesmo digitada com teclas reais, a legenda do reel novo saiu vazia ("Seu reel" na lista); corrigir logo depois por Ações > Editar reel > digitar > Avançar (fechar a dica de hashtag) > Programar. Mudar só o horário: Ações > Reprogramar post.
- 2026-11-19 (Claude): Instagram web não lista posts ARQUIVADOS (/archive/ só tem stories; /api/v1/feed/only_me_feed/ responde "useragent mismatch"). Mas /api/v1/media/<pk>/info/ (pk = shortcode em base64 A-Za-z0-9-_; headers X-IG-App-ID <id> + X-CSRFToken) devolve post arquivado com legenda inteira, curtidas, comentários, play_count e video_duration. A grade atual sai interceptando as respostas graphql "xdt_api__v1__feed__user_timeline_graphql_connection" enquanto rola o perfil (sem play_count). Em aba de fundo, setTimeout fica estrangulado: fazer as chamadas em sequência sem timer. Lista de códigos antigos: instagram/analises/ranking_grade_2026-10-22.csv.
- 2026-11-24 (Claude): a extensão Sort Feed está no Chrome da automação (9222). Na grade do perfil do Instagram, ao passar o mouse num card, aparece uma seta "Download" no canto de baixo à direita, que baixa aquele vídeo ou foto sem abrir o painel. Reels ARQUIVADOS: /api/v1/media/<pk>/info/ entrega o vídeo em até 1440×2560, mas sem áudio (original_sound_info "Áudio indisponível", should_mute_audio=true). Para ter som, desarquivar ou usar o original do HD.
- 2026-11-24 (Claude): NÃO chamar endpoints privados do app (feed/only_me_feed, media/<pk>/unarchive|undo_only_me) por fetch no Chrome da automação. Deram "useragent mismatch"/404 e, logo depois, o Instagram derrubou o sessionid (tela "Continuar como perfil"). Ler /media/<pk>/info/ é ok; desarquivar/arquivar só pelo app (Espelhamento do iPhone).
- 2026-11-24 (Claude): "Áudio indisponível" em reel arquivado some ao desarquivar (o app avisa que o áudio original é reativado); depois disso o Sort Feed baixa com AAC. O Sort Feed entrega 720x1280. Reels que não estão na grade principal aparecem na aba /reels/; o lazy load só funciona com o Chrome visível e rolagem por Input.dispatchMouseEvent mouseWheel. Instagram web não tem "Arquivar" (Gerenciar post só tem Excluir/Editar/Remover da grade). No Espelhamento do iPhone, arrastar não rola; usar scroll com scroll_amount 100 em tela cheia.
- 2026-11-24 (Claude): arquivar/desarquivar reel no app via Espelhamento: arquivo em ☰ > Itens Arquivados (Arquivo de posts, ordem cronológica); desarquivar = ≡ do reel > Mostrar no perfil > confirmar; arquivar = ≡ (canto inferior direito do viewer) > Gerenciar > Itens Arquivados > confirmar. A aba Reels do app é cronológica e só atualiza depois de puxar o topo. O viewer avança sozinho para o próximo reel: conferir a legenda ao fundo do diálogo antes de confirmar.
- 2026-11-26 (Claude): Business Suite > Criar reel > Compartilhar > Legendas e traduções: 'Traduzir sua voz com a Meta AI' abre diálogo com 'Traduzir para' (lista de idiomas), 'Adicionar sincronização labial' e 'Revisar antes de publicar' (ligado por padrão: a tradução só sai depois de aprovada). Regra do o médico: ligar sempre com Inglês, nos vídeos dele e da a esposa.
- 2026-11-26 (Claude): Business Suite > Criar reel (página FB): legenda digitada após focar a caixa por JS (el.focus()+type_text) aparece no editor mas é salva VAZIA ('Seu reel' na lista de Programados); 20 reels saíram assim. O único que salvou (v06) teve clique real do chrome-devtools (click no uid do textbox) antes do type_text, sem voltar etapa. Conferir sempre a coluna Título em Programados depois de cada um. Após ~20 uploads seguidos o Facebook bloqueia novos envios ('Limitamos a frequência com que você pode postar...'): espaçar os envios. Tradução de voz Meta AI na página nova: liberou 1 e depois 'excedeu o número máximo de traduções'.

## 2026-11-26 — Business Suite: data de programação de reel
- Para mudar o dia no composer de reels: clique real no textbox "Seletor de data" abre um calendário; os dias aparecem como botões "Sunday, 29 November 2026" (nome em inglês). Clique real no botão do dia; depois clique em cada spinbutton (horas/minutos) e type_text. Conferir pelos inputs/aria-valuenow antes de Programar.
- Limite 1390008 de envios liberou em menos de 13 h; 9 envios seguidos depois disso passaram sem bloqueio.
- "Compartilhar nos grupos" fica desativado quando "Programar" está marcado; só ativa em "Compartilhar agora".
- 2026-11-30 (Claude): "Reel de teste" (trial reel) do Instagram NÃO existe no Business Suite (Criar reel > Compartilhar) nem no instagram.com (Criar > Configurações avançadas só tem ocultar curtidas e desativar comentários). instagram.com tem "Programar conteúdo". Reel de teste só pelo app do celular ou pela API (skill reels-de-teste, token pendente em ~/.instagram-teste.env).

## 2026-12-02 — Reels composer do Business Suite pode perder a legenda
Em 11 de 15 reels programados pelo reels_composer, a legenda aparecia no campo antes de Programar, mas a lista de programados mostrava "Seu reel" e a busca por legenda não achava nada. Conferir SEMPRE depois de programar: em scheduled_posts, nenhuma linha "Seu reel" e a busca pelo começo da legenda deve achar o post. Corrigir abrindo latest/composer/?...&business_content_id=<ID> (ID em "Identificação:" no painel de detalhes) e digitar com type_text + Enter (execCommand insertText duplica o texto). Depois, clicar em Programar.

## 2026-12-03 — Business Suite: legenda de reel JÁ publicado (Claude)
Reel publicado ficou "Seu reel" (legenda perdida no reels_composer). Caminho que funciona: Conteúdo > Publicados > clicar no título do post (abre object_insights) > botão "..." no topo > "Editar post" → "Editar post publicado". Digitar com type_text + Enter; depois das hashtags clicar no título "Detalhes do post" para fechar a sugestão de hashtag; "Publicar" ali só salva a edição. O menu da linha na lista e o menu do reel em facebook.com NÃO têm Editar.

## 2026-12-03 — Business Suite: legenda some no reel programado pelo reels_composer
Ao programar reel pelo reels_composer (com Instagram desmarcado em "Postar em"), a legenda digitada some: o post aparece em Programados como "Seu reel" e o "Editar post" abre com o campo vazio. Conserto: Programados → clicar no título → "..." do painel Detalhes → Editar post → digitar a legenda no campo "Escreva..." → Programar (botão de baixo). Data e hora se mantêm. Sempre conferir a coluna Título em Programados depois de programar.
Complemento (2026-12-03): logo depois de programar, o "Editar post" pode dar "Não foi possível editar o post. Recarregue a página." enquanto o vídeo ainda processa (prévia indisponível). Esperar ~1,5 min e repetir.
