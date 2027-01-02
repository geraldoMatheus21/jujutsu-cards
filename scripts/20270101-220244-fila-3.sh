cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || { echo "FALTA acao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/acao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("import { mitigarComSwitch } from './mitigacao';","import { mitigarComSwitch, rolarDadoPotencia } from './mitigacao';");
rep("function acaoAtaqueBasico(\n  partida: PartidaEstado,\n  id_atacante: IdJogador,\n  id_alvo: IdJogador,\n  rng: () => number","function acaoAtaqueBasico(\n  partida: PartidaEstado,\n  id_atacante: IdJogador,\n  id_alvo: IdJogador,\n  intencao: IntencaoAcao,\n  rng: () => number");
rep("return acaoAtaqueBasico(partida, id_atacante, id_alvo, rng);","return acaoAtaqueBasico(partida, id_atacante, id_alvo, intencao, rng);");
fs.writeFileSync(p,c);console.log('ok A');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: ataque basico recebe intencao (slot 05)" || echo nada
git pull --rebase --autostash origin main || true
git push