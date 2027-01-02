cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || exit 1
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes('alcanceHex')){console.log('JA import');process.exit(0)}
const a="import{hexDistance,hexNeighbors,type Hex}from'../engine/hexGrid';";
if(!c.includes(a))throw new Error('ancora hexGrid import');
c=c.replace(a,a+"\nimport{hexesEmAlcance}from'../engine/alcanceHex';\nimport{podeClicarHex,hexValidoParaMover}from'../engine/cliqueHex';");
fs.writeFileSync(p,c);console.log('ok import hex helpers');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: import alcanceHex/cliqueHex na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push