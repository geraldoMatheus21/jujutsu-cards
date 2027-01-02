cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  const alcance_raw = intencao.parametros?.alcance;","  if (!atacante.ficha.id.toLowerCase().includes('nobara')) {\n    return { ok: false, motivo: 'boneco_exclusivo_nobara', partida, logs };\n  }\n  const alcance_raw = intencao.parametros?.alcance;");
fs.writeFileSync(p,c);console.log('ok bonyeo nobara');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: boneco de palha exclusivo Nobara (slot 19)" || echo nada
git pull --rebase --autostash origin main || true
git push