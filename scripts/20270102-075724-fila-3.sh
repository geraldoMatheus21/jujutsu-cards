cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("): PartidaEstado {\n  const alvo = partida.jogadores[id_alvo];\n\n  const _cm = modificadoresAgregados","): PartidaEstado {\n  const alvo = partida.jogadores[id_alvo];\n\n  if (alvo.dominio_simples && alvo.dominio_simples.ativo && alvo.dominio_simples.carga >= 1) {\n    logs.push({ turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'status', mensagem: `${alvo.ficha.name} está em Domínio Simples — dano anulado`, alvo: id_alvo });\n    return partida;\n  }\n\n  const _cm = modificadoresAgregados");
fs.writeFileSync(p,c);console.log('ok acao imunidade dominio simples');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: imunidade do Dominio Simples" || echo nada
git pull --rebase --autostash origin main || true
git push