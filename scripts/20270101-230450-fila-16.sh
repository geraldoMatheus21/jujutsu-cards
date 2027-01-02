cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/partida.ts || { echo "FALTA partida $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/partida.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("    pv_atual: switch_res.stats_efetivos.pv_base,\n    pv_max: switch_res.stats_efetivos.pv_base,","    pv_atual: switch_res.stats_efetivos.pv_base,\n    pv_max: switch_res.stats_efetivos.pv_base,\n    alma_segmentos: 4,");
fs.writeFileSync(p,c);console.log('ok partida alma_segmentos');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "partida: alma_segmentos inicial (slot 12)" || echo nada
git pull --rebase --autostash origin main || true
git push