cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<ArenaLayout ')){console.log('JA layout');process.exit(0)}
const i0=c.indexOf('return(<div className="arena-combate-tatica"');
if(i0<0)throw new Error('ancora root');
const o=c.indexOf('>',i0)+1;
const iClose=c.lastIndexOf('</div>)}');
if(iClose<0)throw new Error('ancora close');
let inner=c.slice(o,iClose);
const iT=inner.indexOf('<TopoArena ');
if(iT<0)throw new Error('sem TopoArena');
const iTE=inner.indexOf('/>',iT)+2;
const topo=inner.slice(0,iTE);
let rest=inner.slice(iTE);
const iC=rest.indexOf('<ColunaDireita ');
if(iC<0)throw new Error('sem ColunaDireita');
const iCE=rest.indexOf('/>',iC)+2;
const coluna=rest.slice(iC,iCE);
const centro=rest.slice(0,iC)+rest.slice(iCE);
const out='return(<ArenaLayout topo={<>{'+topo+'}</>} coluna={<>{'+coluna+'}</>} centro={<>{'+centro+'}</>} dock={<></>} />)';
c=c.slice(0,i0)+out+c.slice(iClose+'</div>)}'.length);
fs.writeFileSync(p,c);console.log('ok ArenaLayout');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: ArenaLayout em 3 zonas (topo/coluna/centro)" || echo nada
git pull --rebase --autostash origin main || true
git push