cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<CartaoFeiticeiro ')){console.log('JA cartao');process.exit(0)}
const i=c.indexOf('Ações — {ativo.ficha.name}');
if(i<0)throw new Error('ancora acoes');
const end=c.indexOf('</div>',i)+6;
const ins='\n<CartaoFeiticeiro nome={ativo.ficha.name} pv={ativo.pv_atual} pvMax={ativo.pv_max} almaSegmentos={ativo.alma_segmentos} ea={ativo.ea_atual} eaMax={ativo.ea_max} eaOn={ativo.estado_foguinho==="ON"} />\n<PainelAtributos atributos={(ativo as any).atributos_10 ?? {}} nucleo={(ativo as any).nucleo_switch_cor} />';
c=c.slice(0,end)+ins+c.slice(end);
fs.writeFileSync(p,c);console.log('ok cartao+atributos');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: CartaoFeiticeiro + PainelAtributos na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push