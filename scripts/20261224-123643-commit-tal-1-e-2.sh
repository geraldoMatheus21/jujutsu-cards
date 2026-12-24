#!/usr/bin/env bash
# commit-task-1-2.sh — commita o estado após task-1 e task-2
# Uso: ./commit-task-1-2.sh            (na raiz do repo)
#      ./commit-task-1-2.sh /caminho   (raiz alternativa)
#
# Idempotente: se não houver nada staged, sai 0 sem commitar.

set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

# 1) Sanidade git ---------------------------------------------------------------
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
  echo "ERRO: '$ROOT' não é um repositório git" >&2
  exit 1
}

# 2) Aviso de branch (não falha — só avisa se saiu da main) --------------------
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [ "$CURRENT_BRANCH" != "main" ]; then
  echo "AVISO: branch atual é '$CURRENT_BRANCH' (spec pede 'main')" >&2
fi

# 3) Aviso se user.name/email não estiverem configurados ----------------------
if ! git config user.email >/dev/null 2>&1 || ! git config user.name >/dev/null 2>&1; then
  echo "AVISO: git user.name/user.email não configurados — o commit pode falhar" >&2
fi

# 4) Arquivos produzidos por task-1 e task-2 -----------------------------------
FILES=(
  "data/config/rules-global.json"
  "data/characters/01-yuji-itadori-morte-feto.json"
)

# 5) .gitkeep nos dirs vazios criados pela task-1 ------------------------------
KEEP_DIRS=( "assets" "data/decks" )
for d in "${KEEP_DIRS[@]}"; do
  if [ -d "$d" ] && [ -z "$(ls -A "$d")" ]; then
    : > "$d/.gitkeep"
    FILES+=("$d/.gitkeep")
  fi
done

# 6) Verifica que tudo existe (defesa contra rodar fora de ordem) --------------
missing=0
for f in "${FILES[@]}"; do
  [ -e "$f" ] || { echo "FALTANDO: $f" >&2; missing=$((missing+1)); }
done
[ "$missing" -eq 0 ] || {
  echo "ERRO: $missing arquivo(s) ausente(s) — rode task-1 e task-2 primeiro" >&2
  exit 1
}

# 7) Stage explícito (não usa 'git add -A' — evita arrastar lixo) --------------
git add "${FILES[@]}"

# 8) Idempotência: se nada staged, sai limpo -----------------------------------
if git diff --cached --quiet; then
  echo "OK: nada pra commitar (árvore já está em dia)"
  exit 0
fi

# 9) Commit --------------------------------------------------------------------
git commit -m "seed(jujutsu-cards): task-1 e task-2 — estrutura, rules-global e ficha 01

- data/config/rules-global.json: tabelas de grau, fórmulas (mitigação estilo LoL,
  switch EA, Mugen), cores de delta de recurso e escala de nivel_barreira,
  classe de shikigamis.
- data/characters/01-yuji-itadori-morte-feto.json: ficha canônica do Yuji
  (11 slots + nivel_barreira + skills).
- .gitkeep em assets/ e data/decks/ (dirs vazios não rastreados pelo git)."

echo "OK: commit — $(git rev-parse --short HEAD) @ $CURRENT_BRANCH"
echo "    $(git log -1 --pretty='%s')"