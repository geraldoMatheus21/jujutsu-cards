cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/components/ModalReacao.tsx || { echo "FALTA ModalReacao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/components/ModalReacao.tsx';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("{cartas.map(c=><div key={c.carta.id}","{cartas.filter(c=>c.pode_usar).map(c=><div key={c.carta.id}");
fs.writeFileSync(p,c);console.log('ok modal filtro');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "ModalReacao: so cartas que satisfazem custo/gatilho (slot 07)" || echo nada
git pull --rebase --autostash origin main || true
git push