cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; mkdir -p docs
cat > docs/pendencias.md <<'EOF'
# Pendencias de teste

## Automatico (vitest)
- rodar `npx vitest run` — ver suites novas: tecnica, wireframe-regras, mitigacao-alma, pov-hex,
  nobara-regras, shikigami-cpu, armas-proximidade, armas-drop, todo-boogie, inumaki-panda,
  geto-invocacao, bot-replay, alcanceHex, cliqueHex, helpers-wireframe, visao-presenca.

## Manual (navegador)
1. ArenaLayout 3 zonas; TopoArena (alvo/foco + 5x5); ColunaDireita (filtros + fila T1xT2)
2. ZoomControles (+/-/reset); destaque de alcance no tabuleiro; guard de clique
3. Docks: Ataque, Condicoes, FilaMovimento 3-3-3-5, CartaoFeiticeiro, InventarioArmas, Skills, Artes Marciais
4. POV: p2Visivel, range de visao, mensagem de presenca
5. 22 fichas (14..22 do cadastro) carregando no select; atributos_10

## Falta de ligacao (nao testavel ainda)
- botPov/heuristica nao chamados pelo botIa
- validarBoot nao chamado no App
- gerarSnapshot nao chamado no replayExport
- dominio/dominioSimples/amplificacao/dedoSukuna/barreiraV2/automitigacao/esquiva: funcoes sem uso em acao/turno

## Sabido quebrado (pre-existente)
- 9 testes: shikigami (5), botIa (2), torcer (1), partida-Nobara (1)
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "docs: pendencias de teste" || echo nada
git pull --rebase --autostash origin main || true
git push