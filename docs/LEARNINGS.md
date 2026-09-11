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
