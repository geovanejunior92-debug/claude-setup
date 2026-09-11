#!/bin/bash
# Sincroniza a skill edvid com o GitHub ao fim de cada sessão.
# Silencioso quando não há mudanças. Nunca força push. Nunca commita segredo.
# Log: ~/.claude/hooks/edvid-sync.log
set -u
export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export GIT_TERMINAL_PROMPT=0        # falha rápido em vez de travar pedindo senha
export GIT_ASKPASS=/usr/bin/true

D="$HOME/.agents/skills/edvid"
LOG="$HOME/.claude/hooks/edvid-sync.log"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

[ -d "$D/.git" ] || exit 0
[ -n "$(git -C "$D" status --porcelain 2>/dev/null)" ] || exit 0

# respeita o lock entre agentes: se o Astra (ou qualquer outro) esta no diretorio,
# nao commitar o trabalho dele pela metade. Ver ~/.agents/AGENTS-STATE.md
LK="$HOME/.agents/bin/agent-lock.sh"
if [ -x "$LK" ]; then
  ST=$("$LK" status "$D" 2>/dev/null)
  case "$ST" in
    *livre*|*Claude*) : ;;
    *) log "PULADO - recurso travado por outro agente: $ST"; exit 0 ;;
  esac
fi

git -C "$D" add -A 2>>"$LOG"

# trava: nada sensível nem backup pode entrar no commit
if git -C "$D" diff --cached --name-only | grep -qiE '(^|/)\.env($|\.)|\.(key|pem)$|\.bak'; then
  git -C "$D" reset -q
  log "ABORTADO - arquivo sensivel ou backup apareceu no stage; nada foi enviado"
  exit 0
fi

[ -n "$(git -C "$D" diff --cached --name-only)" ] || exit 0

N=$(git -C "$D" diff --cached --name-only | wc -l | tr -d ' ')
git -C "$D" commit -q -m "chore(edvid): ajustes da sessao de $(date '+%d/%m/%Y %H:%M')" 2>>"$LOG" || {
  log "commit FALHOU"; exit 0; }

if git -C "$D" push -q origin main 2>>"$LOG"; then
  log "ok - $N arquivo(s) enviados"
else
  log "push FALHOU (remoto divergiu ou sem rede) - commit ficou local, rode: git -C '$D' push origin main"
fi
exit 0
