#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys,re
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'const seeds = useMemo(' in s: print('SKIP: ja aplicado'); sys.exit(0)
m=re.search(r"const partidaInicial = useMemo\([\s\S]*?\n\s*\[fichas\]\s*\n\s*\);", s)
if not m: print('ERRO: bloco partidaInicial nao encontrado'); sys.exit(1)
ins="\n\n  const seeds = useMemo(() => {\n    const out: Record<string, ShikigamiSeed> = {};\n    for (const t of getShikigamisSeed().tokens) out[t.id] = t;\n    return out;\n  }, []);"
s=s[:m.end()]+ins+s[m.end():]
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY