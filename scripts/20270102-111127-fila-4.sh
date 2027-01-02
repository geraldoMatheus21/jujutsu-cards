cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('<ZoomControles ')){console.log('JA zoom');process.exit(0)}
const a=c.indexOf('Zoom da arena');
if(a<0)throw new Error('ancora zoom');
const start=c.lastIndexOf('<div',a);
const end=c.indexOf('</div>',a)+6;
if(start<0||end<6)throw new Error('janela zoom');
c=c.slice(0,start)+'<ZoomControles zoom={zoomArena} onZoom={setZoomArena} />'+c.slice(end);
fs.writeFileSync(p,c);console.log('ok zoom');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: ZoomControles na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push