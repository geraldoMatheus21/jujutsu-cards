cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; mkdir -p docs
cat > docs/arquitetura.md <<'EOF'
# Arquitetura (resumo)

- src/engine/acao.ts — resolverAcao (case tecnica, arte marcial, ataque basico, prego, grampo, boneco...)
- src/engine/mitigacao.ts — mitigarComSwitch, dado de potencia por grau, esquiva, automitigacao
- src/engine/turno.ts — fases, cadencia 3-3-3-5, regen EA, ecos, tick dos sistemas
- src/engine/reacao.ts / condicao.ts — cartas de reacao e condicao
- src/engine/barreiraV2.ts, dominio.ts, dominioSimples.ts, amplificacao.ts, dezSombras.ts, dedoSukuna.ts
- src/components/ArenaLayout/TopoArena/ColunaDireita/Dock*/CartaoFeiticeiro/PainelAtributos...
- data/characters: 22 fichas (atributos_10)
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "docs: arquitetura" || echo nada
git pull --rebase --autostash origin main || true
git push