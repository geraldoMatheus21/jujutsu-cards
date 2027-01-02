cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<DockCondicoes ')){console.log('JA condicoes');process.exit(0)}
const i=c.indexOf('Condições:');
if(i<0)throw new Error('ancora condicoes');
const end=c.indexOf('</div>',i)+6;
const ins='\n<DockCondicoes itens={condCards.map(cc=>({id:cc.id,nome:cc.nome,turnos:cc.duracao_rodadas}))} onAtivar={(id)=>ativarC(id)} />';
c=c.slice(0,end)+ins+c.slice(end);
fs.writeFileSync(p,c);console.log('ok dock condicoes');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockCondicoes na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push