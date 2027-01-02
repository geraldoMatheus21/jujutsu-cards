cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  const partida_pos = aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);","  const kkCfg = (rulesGlobal as any)?.kokusen ?? {};\n  const kkProb = typeof kkCfg.prob === 'number' ? kkCfg.prob : 0.05;\n  const kkMult = typeof kkCfg.mult_dano === 'number' ? kkCfg.mult_dano : 2.5;\n  const kokusen = acertou && rng() < kkProb;\n  if (kokusen) {\n    dano_bruto = dano_bruto * kkMult;\n    log(partida, logs, { tipo: 'acao', mensagem: `KOKUSEN! dano x${kkMult}`, autor: id_atacante, alvo: id_alvo, payload: { kokusen: true, mult: kkMult } });\n  }\n  let partida_pos = aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);\n  if (kokusen) {\n    const jk = partida_pos.jogadores[id_atacante];\n    const ganho = Math.round(jk.ea_max * (typeof kkCfg.restaura_ea_pct === 'number' ? kkCfg.restaura_ea_pct : 0.1));\n    partida_pos = { ...partida_pos, jogadores: { ...partida_pos.jogadores, [id_atacante]: { ...jk, ea_atual: Math.min(jk.ea_max, jk.ea_atual + ganho) } } };\n  }");
fs.writeFileSync(p,c);console.log('ok acao kokusen basico');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: kokusen no ataque basico (slot 15)" || echo nada
git pull --rebase --autostash origin main || true
git push