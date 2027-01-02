cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('destaque={hexesEmAlcance')){console.log('JA destaque');process.exit(0)}
const a='alcance={2} onHex={moverHex}';
if(!c.includes(a))throw new Error('ancora tabuleiro');
c=c.replace(a,"alcance={2} destaque={hexesEmAlcance(partida.posicao_hex?.[partida.jogador_ativo] ?? {q:0,r:0}, 2).map((h)=>h.q+','+h.r)} onHex={moverHex}");
fs.writeFileSync(p,c);console.log('ok destaque');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: destaque de alcance no tabuleiro (alcanceHex)" || echo nada
git pull --rebase --autostash origin main || true
git push