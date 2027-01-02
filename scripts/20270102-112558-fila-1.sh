cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<FilaMovimento')){console.log('JA fila mov');process.exit(0)}
const i=c.indexOf('Movimentos neste turno:');
if(i<0)throw new Error('ancora mov');
const end=c.indexOf('</div>',i)+6;
c=c.slice(0,end)+'\n<FilaMovimento total={3} usados={movimentos} />'+c.slice(end);
fs.writeFileSync(p,c);console.log('ok fila movimento');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: FilaMovimento na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push