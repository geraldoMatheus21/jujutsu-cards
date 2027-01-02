cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  log(partida, logs, {\n    tipo: 'acao',\n    mensagem: `${atacante.ficha.name} desfere ataque básico em ${alvo.ficha.name}`","  const comEa = Boolean(intencao.parametros?.com_ea);\n  if (comEa && atacante.estado_foguinho !== 'ON') return { ok: false, motivo: 'energia_amaldicoada_desligada', partida, logs };\n\n  log(partida, logs, {\n    tipo: 'acao',\n    mensagem: `${atacante.ficha.name} desfere ataque básico em ${alvo.ficha.name}`");
rep("  const dano_bruto =\n    atacante.ficha.id.toLowerCase().includes('megumi')","  let dano_bruto =\n    atacante.ficha.id.toLowerCase().includes('megumi')");
fs.writeFileSync(p,c);console.log('ok B1');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: com_ea no ataque basico (slot 05)" || echo nada
git pull --rebase --autostash origin main || true
git push