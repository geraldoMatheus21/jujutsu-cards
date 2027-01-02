cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  const novo_alvo: JogadorEstado = {\n    ...alvo,\n    barreira: res.barreira_resultante,","  if (res.barreira_quebrada) {\n    log(partida, logs, {\n      tipo: 'barreira',\n      mensagem: `Barreira de ${alvo.ficha.name} quebrou — gatilho ao_quebrar_barreira`,\n      alvo: id_alvo,\n      payload: { gatilho: 'ao_quebrar_barreira' },\n    });\n  }\n\n  const novo_alvo: JogadorEstado = {\n    ...alvo,\n    barreira: res.barreira_resultante,");
fs.writeFileSync(p,c);console.log('ok acao quebra barreira');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: log/gatilho ao_quebrar_barreira (slot 08)" || echo nada
git pull --rebase --autostash origin main || true
git push