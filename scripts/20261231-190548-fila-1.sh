#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'replayPayload' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="import { buildArteMarcialDeck } from './engine/deckBuilder';"
b1=a1+"\nimport { validarReplay, type ReplayPayload } from './engine/replayExport';"
a2="const [fichas, setFichas] = useState<PersonagemBase[]>([]);"
b2=a2+"\n  const [replayPayload, setReplayPayload] = useState<ReplayPayload | null>(null);\n  const lerReplay = (e: any) => { const f = e.target.files?.[0]; if (!f) return; f.text().then((t: string) => { try { const o = JSON.parse(t); const v: any = validarReplay(o); if (!v.ok) { setBootErros((p) => [...p, 'replay: ' + (v.erros || []).join(', ')]); return; } setReplayPayload(o as ReplayPayload); } catch { setBootErros((p) => [...p, 'replay: json invalido']); } }); };"
a3="<ArenaCombateTatico"
b3="<input type=\"file\" accept=\".json\" onChange={lerReplay} style={{ marginBottom: 8 }} />\n              <ArenaCombateTatico"
a4="deps={deps}"
b4="deps={deps}\n                replay_payload={replayPayload ?? undefined}"
if a1 not in s or a2 not in s or a3 not in s or a4 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1).replace(a3,b3,1).replace(a4,b4,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY