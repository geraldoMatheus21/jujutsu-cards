cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<ColunaDireita ')){console.log('JA coluna');process.exit(0)}
const j=c.indexOf('<TopoArena ');
if(j<0)throw new Error('ancora topo');
const end=c.indexOf('/>',j)+2;
c=c.slice(0,end)+'\n<ColunaDireita logs={partida.log_combate} t1="T1" t2="T2" />'+c.slice(end);
fs.writeFileSync(p,c);console.log('ok coluna');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: ColunaDireita na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push