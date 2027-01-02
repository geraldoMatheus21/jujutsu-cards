cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  const partida_pos = aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);","  if (comEa) {\n    const d = rolarDadoPotencia(atacante.ficha.schema_slots['1_grau'], rng);\n    dano_bruto = dano_bruto * d.pct;\n    log(partida, logs, {\n      tipo: 'acao',\n      mensagem: `Dado de potencia (${atacante.ficha.schema_slots['1_grau']}): d${d.faces}=${d.face} -> x${d.pct}`,\n      autor: id_atacante,\n      alvo: id_alvo,\n      payload: { face: d.face, faces: d.faces, pct: d.pct },\n    });\n  }\n  const partida_pos = aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);");
fs.writeFileSync(p,c);console.log('ok B2');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: dado de potencia no ataque basico (slot 05)" || echo nada
git pull --rebase --autostash origin main || true
git push