#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R" <<'PY'
import sys,os
p=os.path.join(sys.argv[1],'docs/teste-arena.md')
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
os.makedirs(os.path.dirname(p),exist_ok=True)
open(p,'w',encoding='utf-8').write('''# Teste manual — Arena Jujutsu Cards

- [ ] Abrir a aba Arena: 2 fichas carregam, jogador ativo destacado.
- [ ] Ataque Básico: log de acerto, dano, PV diminui.
- [ ] Arte marcial (carta na mão): gasta EA, aplica dano, faixa de alcance.
- [ ] Ativar Barreira: barreira sobe, EA debita.
- [ ] Próximo Turno: só troca após ter agido (flag agiu).
- [ ] Reação: atacar e escolher carta no ModalReacao; PV/EA ajustam.
- [ ] Condição: ativar "Névoa Amaldiçoada" e ver condMods na faixa.
- [ ] Distância: régua avança/recua; ataque fora do alcance dá fora_de_alcance.
- [ ] Modo CPU: botão "CPU joga" quando p2.
- [ ] Fim: Partida encerrada → ModalFimPartida; Exportar Replay (JSON); onReiniciar.
- [ ] Replay: escolher o JSON exportado e andar com <->.
''')
print('OK:',p)
PY