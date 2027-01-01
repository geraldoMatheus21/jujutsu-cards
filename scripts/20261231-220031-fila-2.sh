#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/TabuleiroHex.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'destaque' in s: print('SKIP: ja aplicado'); sys.exit(0)
s=s.replace("export interface TabuleiroHexProps { raio?: number; size?: number; p1?: Hex; p2?: Hex; onHex?: (h: Hex) => void; }",
"export interface TabuleiroHexProps { raio?: number; size?: number; p1?: Hex; p2?: Hex; destaque?: string[]; onHex?: (h: Hex) => void; }",1)
s=s.replace("export function TabuleiroHex({ raio = 5, size = 28, p1, p2, onHex }: TabuleiroHexProps): React.ReactElement {",
"export function TabuleiroHex({ raio = 5, size = 28, p1, p2, destaque = [], onHex }: TabuleiroHexProps): React.ReactElement {")
s=s.replace("const fill = p1 && hexKey(p1) === key ? '#1e88e5' : p2 && hexKey(p2) === key ? '#e65100' : '#222';",
"const fill = p1 && hexKey(p1) === key ? '#1e88e5' : p2 && hexKey(p2) === key ? '#e65100' : destaque.includes(key) ? '#2e7d32' : '#222';")
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY