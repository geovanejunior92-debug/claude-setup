#!/bin/bash
# agent-lock.sh — exclusao mutua entre agentes na mesma maquina (Claude Code, Codex/Astra).
# Vale para QUALQUER recurso compartilhado: uma skill, um repo, uma pasta de projeto, um arquivo de config.
#
#   agent-lock.sh acquire <recurso> <agente> ["nota"]
#   agent-lock.sh release <recurso> [--force]
#   agent-lock.sh status  [recurso]
#   agent-lock.sh help
#
# Atomico via mkdir. Lock expira sozinho (padrao 45 min, AGENT_LOCK_TTL muda) para que
# uma sessao morta nao trave o outro agente para sempre.
set -u
LOCKS="$HOME/.agents/locks"
TTL=${AGENT_LOCK_TTL:-45}
mkdir -p "$LOCKS" 2>/dev/null

# BUG CORRIGIDO 2026-09-10, relatado pelo Astra: a versao anterior confundia
# "mkdir falhou" com "lock esta tomado". Num ambiente restrito (sandbox sem
# escrita em ~/.agents/locks) o acquire respondia OCUPADO enquanto o status
# dizia que nao havia lock nenhum — sintoma sem causa visivel, e o agente
# ficava sem poder registrar nada. Escrever e um pre-requisito do mecanismo:
# quando falta, isso e um ERRO DE AMBIENTE (exit 3) e tem que dizer o nome.
if [ ! -d "$LOCKS" ] || [ ! -w "$LOCKS" ]; then
  echo "ERRO DE AMBIENTE — nao consigo escrever em $LOCKS"
  echo "Isso NAO significa que o recurso esta ocupado. O mecanismo de lock nao"
  echo "funciona aqui: provavelmente a sessao roda em sandbox sem escrita nessa"
  echo "pasta. Rode fora da restricao, ou avise o usuario — nao siga editando"
  echo "recurso compartilhado sem lock."
  exit 3
fi

slug() { printf '%s' "$1" | sed "s|^$HOME|HOME|" | tr '/ ' '__' | tr -cd '[:alnum:]._-' | cut -c1-80; }
now()  { date +%s; }
field(){ grep "^$2=" "$1/meta" 2>/dev/null | head -1 | cut -d= -f2-; }

case "${1:-help}" in

acquire)
  [ $# -ge 3 ] || { echo "uso: agent-lock.sh acquire <recurso> <agente> [nota]"; exit 2; }
  RES="$2"; WHO="$3"; NOTE="${4:-}"
  D="$LOCKS/$(slug "$RES").lock"
  if mkdir "$D" 2>/dev/null; then
    printf 'agente=%s\npid=%s\nrecurso=%s\nts=%s\nnota=%s\n' "$WHO" "$$" "$RES" "$(now)" "$NOTE" > "$D/meta"
    echo "OK — lock de '$RES' para $WHO (expira em ${TTL}min)"
    exit 0
  fi
  TS=$(field "$D" ts); OWN=$(field "$D" agente); NT=$(field "$D" nota)
  AGE=$(( ( $(now) - ${TS:-0} ) / 60 ))
  if [ "${TS:-0}" -gt 0 ] && [ "$AGE" -lt "$TTL" ]; then
    echo "OCUPADO — '$RES' esta com $OWN ha ${AGE}min. ${NT:+($NT) }Expira em $((TTL-AGE))min."
    echo "NAO edite este recurso agora. Trabalhe em outra coisa ou avise o usuario."
    exit 1
  fi
  rm -rf "$D"
  if mkdir "$D" 2>/dev/null; then
    printf 'agente=%s\npid=%s\nrecurso=%s\nts=%s\nnota=%s\n' "$WHO" "$$" "$RES" "$(now)" "$NOTE" > "$D/meta"
    echo "RECLAMADO — lock de '$RES' estava vencido (${AGE}min, dono $OWN) e passou para $WHO"
    exit 0
  fi
  # So chega aqui se o mkdir falhou DUAS vezes. Distinguir a causa importa: se o
  # diretorio existe, foi corrida de verdade; se nao existe, o mkdir falhou por
  # outro motivo e chamar isso de OCUPADO e mentir sobre o estado do sistema.
  if [ -d "$D" ]; then
    echo "OCUPADO — corrida com outro agente em '$RES'. Tente de novo."; exit 1
  fi
  echo "ERRO — nao consegui criar o lock em $D e o diretorio nao existe."
  echo "NAO e ocupacao: e falha de escrita. Verifique permissao em $LOCKS."
  exit 3
  ;;

release)
  [ $# -ge 2 ] || { echo "uso: agent-lock.sh release <recurso> [--force]"; exit 2; }
  RES="$2"; D="$LOCKS/$(slug "$RES").lock"
  [ -d "$D" ] || { echo "nada a liberar em '$RES'"; exit 0; }
  rm -rf "$D" && echo "liberado — '$RES'"
  ;;

status)
  if [ $# -ge 2 ]; then
    D="$LOCKS/$(slug "$2").lock"
    [ -d "$D" ] || { echo "'$2' esta livre"; exit 0; }
    echo "'$2' — $(field "$D" agente), ha $(( ( $(now) - $(field "$D" ts) ) / 60 ))min"
    exit 0
  fi
  N=$(find "$LOCKS" -maxdepth 1 -name '*.lock' 2>/dev/null | wc -l | tr -d ' ')
  [ "$N" = "0" ] && { echo "nenhum recurso travado — ninguem mais esta trabalhando"; exit 0; }
  echo "recursos travados agora:"
  for D in "$LOCKS"/*.lock; do
    [ -d "$D" ] || continue
    TS=$(field "$D" ts); AGE=$(( ( $(now) - ${TS:-0} ) / 60 ))
    [ "$AGE" -ge "$TTL" ] && MARK=" [VENCIDO]" || MARK=""
    echo "  $(field "$D" recurso) — $(field "$D" agente), ${AGE}min$MARK  $(field "$D" nota)"
  done
  ;;

help|*)
  sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
  ;;
esac
