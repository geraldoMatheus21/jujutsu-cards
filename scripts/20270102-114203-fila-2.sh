cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('podeClicarHex(vezCpu')){console.log('JA guard');process.exit(0)}
const a="if(vezCpu||encerrada||movimentos>=3)return;const atual=partida.posicao_hex?.[partida.jogador_ativo]??(partida.jogador_ativo==='p1'?{q:-3,r:0}:{q:3,r:0});if(hexDistance(atual,h)!==1||hexDistance({q:0,r:0},h)>raioHex)return;";
if(!c.includes(a))throw new Error('ancora moverHex');
c=c.replace(a,"if(!podeClicarHex(vezCpu,encerrada)||movimentos>=3)return;const atual=partida.posicao_hex?.[partida.jogador_ativo]??(partida.jogador_ativo==='p1'?{q:-3,r:0}:{q:3,r:0});if(!hexValidoParaMover(atual,h,raioHex))return;");
fs.writeFileSync(p,c);console.log('ok guard clique');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: guard do clique via cliqueHex" || echo nada
git pull --rebase --autostash origin main || true
git push