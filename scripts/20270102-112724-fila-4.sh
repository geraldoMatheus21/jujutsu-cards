cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<DockArtesMarciais ')){console.log('JA artes');process.exit(0)}
const i=c.indexOf('Ações — {ativo.ficha.name}');
if(i<0)throw new Error('ancora acoes');
const end=c.indexOf('</div>',i)+6;
const ins='\n<DockArtesMarciais artes={ativo.cartas_mao.filter((x:any)=>x.tipo==="arte_marcial").map((x:any)=>({id:x.id,nome:x.nome,danoMedio:danoMedioCarta(ativo,x)}))} onUsar={(id)=>uc(id)} />';
c=c.slice(0,end)+ins+c.slice(end);
fs.writeFileSync(p,c);console.log('ok dock artes');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockArtesMarciais na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push