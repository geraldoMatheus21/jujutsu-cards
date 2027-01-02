cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<InventarioArmas ')){console.log('JA inventario');process.exit(0)}
const i=c.indexOf('Ações — {ativo.ficha.name}');
if(i<0)throw new Error('ancora acoes');
const end=c.indexOf('</div>',i)+6;
const ins='\n<InventarioArmas armas={[ativo.ferramenta_equipada?.nome].filter((x):x is string=>Boolean(x))} equipada={ativo.ferramenta_equipada?.nome ?? null} onEquipar={()=>{}} />';
c=c.slice(0,end)+ins+c.slice(end);
fs.writeFileSync(p,c);console.log('ok inventario');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: InventarioArmas na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push