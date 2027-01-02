cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ArenaCombateTatico.tsx || { echo "FALTA Arena $(pwd)"; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/components/ArenaCombateTatico.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
if(c.includes("from'./ArenaLayout'")){console.log('JA imports');process.exit(0)}
const a="import{PainelShikigami}from'./PainelShikigami';";
if(!c.includes(a))throw new Error('ancora import');
c=c.replace(a,a+"\nimport{ArenaLayout}from'./ArenaLayout';\nimport{TopoArena}from'./TopoArena';\nimport{ColunaDireita}from'./ColunaDireita';\nimport{ZoomControles}from'./ZoomControles';\nimport{PainelAtributos}from'./PainelAtributos';\nimport{CartaoFeiticeiro}from'./CartaoFeiticeiro';");
fs.writeFileSync(p,c);console.log('ok imports');
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: imports dos componentes na Arena" || echo nada
git pull --rebase --autostash origin main || true
git push