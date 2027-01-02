cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<TopoArena ')){console.log('JA topo');process.exit(0)}
const i=c.indexOf("{modo==='replay'");
if(i<0)throw new Error('ancora replay');
const ins='<TopoArena nomeAlvo={oponente.ficha.name} armaAlvo={oponente.ferramenta_equipada?.nome ?? null} foco={!encerrada} timeP1={[{nome:partida.jogadores.p1.ficha.name,segmentos:Math.min(4,Math.ceil(partida.jogadores.p1.pv_atual/Math.max(1,partida.jogadores.p1.pv_max)*4)),vivo:partida.jogadores.p1.pv_atual>0}]} timeP2={[{nome:partida.jogadores.p2.ficha.name,segmentos:Math.min(4,Math.ceil(partida.jogadores.p2.pv_atual/Math.max(1,partida.jogadores.p2.pv_max)*4)),vivo:partida.jogadores.p2.pv_atual>0}]} />\n';
c=c.slice(0,i)+ins+c.slice(i);
fs.writeFileSync(p,c);console.log('ok topo');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: TopoArena na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push