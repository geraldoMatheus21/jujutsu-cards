cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<DockAtaque ')){console.log('JA dock ataque');process.exit(0)}
const i=c.indexOf('Ações — {ativo.ficha.name}');
if(i<0)throw new Error('ancora acoes');
const end=c.indexOf('</div>',i)+6;
const ins='\n<DockAtaque variantes={[{id:"ataque_basico",nome:"Ataque básico",danoMedio:danoMedioBasico(ativo)}]} onUsar={()=>ab()} />\n<DockSkills skills={ativo.ficha.skills.map(s=>({id:s.id,nome:s.nome,custoEa:0}))} onUsar={(id)=>usarSkill(id)} />';
c=c.slice(0,end)+ins+c.slice(end);
fs.writeFileSync(p,c);console.log('ok dock ataque+skills');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockAtaque + DockSkills na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push