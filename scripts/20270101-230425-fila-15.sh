cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  partida_pos = aplicarDanoNoAlvo(partida_pos, id_alvo, dano_bruto, logs);\n\n  return {","  const kkCfg2 = (rulesGlobal as any)?.kokusen ?? {};\n  const kkProb2 = typeof kkCfg2.prob === 'number' ? kkCfg2.prob : 0.05;\n  const kkMult2 = typeof kkCfg2.mult_dano === 'number' ? kkCfg2.mult_dano : 2.5;\n  const kokusen2 = rng() < kkProb2;\n  if (kokusen2) {\n    dano_bruto = dano_bruto * kkMult2;\n    log(partida, logs, { tipo: 'acao', mensagem: `KOKUSEN! dano x${kkMult2}`, autor: id_atacante, alvo: id_alvo, payload: { kokusen: true, mult: kkMult2 } });\n  }\n  partida_pos = aplicarDanoNoAlvo(partida_pos, id_alvo, dano_bruto, logs);\n\n  return {");
fs.writeFileSync(p,c);console.log('ok acao kokusen arte');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: kokusen na arte marcial (slot 15)" || echo nada
git pull --rebase --autostash origin main || true
git push