#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/PainelJogador.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'Alma</div>' in s: print('SKIP: ja aplicado'); sys.exit(0)
a='<div style={S.barraLabel}>PV</div>'
if a not in s: print('ERRO: label PV nao encontrado'); sys.exit(1)
s=s.replace(a,'<div style={S.barraLabel}>Alma</div>',1)
seg=r'''<div style={{display:'flex',gap:4,marginTop:4}}>{[0,1,2,3].map((i)=>{const sg=Math.max(0,Math.min(1,pv_pct*4-i));return <div key={i} style={{flex:1,height:6,borderRadius:2,background:'#2a2a3a'}}><div style={{width:(sg*100)+'%',height:'100%',background:cor_pv,borderRadius:2}}/></div>;})}</div>
      '''
s=s.replace('{/* EA */}', seg+'{/* EA */}',1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY