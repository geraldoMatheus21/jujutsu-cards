#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/docs/hex-grid.md" <<'PY'
import sys,os
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
os.makedirs(os.path.dirname(p),exist_ok=True)
open(p,'w',encoding='utf-8').write('''# Hex Grid (T120–T136)

Feito: `src/engine/hexGrid.ts` (axial, distância, vizinhos, anéis, linha/LoS, clamp, emAlcanceHex, deslocarHex),
`tests/hexGrid.test.ts`, `data/config/hex-grid.json` (raio 5, pointy-top), `src/components/TabuleiroHex.tsx` (SVG mínimo).

Pendente: ocupação shikigami em hex, flanco, hazards, pan/zoom, destaque de alcance, clique→intenção,
toggle Hex/Régua no ArenaCombateTatico, guard CPU no hex.
''')
print('OK:',p)
PY