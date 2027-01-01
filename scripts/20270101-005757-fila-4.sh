#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'started' in s: print('SKIP: ja aplicado'); sys.exit(0)
anchor="const [replayPayload, setReplayPayload] = useState<ReplayPayload | null>(null);"
if anchor not in s: print('ERRO: estado replayPayload nao encontrado'); sys.exit(1)
s=s.replace(anchor, anchor+"\n  const [started, setStarted] = useState(false);\n  const [deckId, setDeckId] = useState('arte-marcial');",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY