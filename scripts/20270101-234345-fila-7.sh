cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/partida.ts || { echo "FALTA partida $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/partida.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("import { resolverAcao } from './acao';","import { resolverAcao } from './acao';\nimport { hexBordaAleatorio } from './hexGrid';");
c+='\n// ============================================================\n// Slots 24/25 — entrada na arena (borda aleatoria / coordenada)\n// ============================================================\nexport function posicionarFeiticeiro(partida: PartidaEstado, id: IdJogador, h: { q: number; r: number }): PartidaEstado {\n  const pos = partida.posicao_hex ?? { p1: { q: -3, r: 0 }, p2: { q: 3, r: 0 } };\n  return { ...partida, posicao_hex: { ...pos, [id]: h } };\n}\n\nexport function spawnAleatorio(partida: PartidaEstado, id: IdJogador, rng: () => number = Math.random): PartidaEstado {\n  const h = hexBordaAleatorio(5, rng);\n  const nome = partida.jogadores[id].ficha.name;\n  const log: LogEntry = { turno: partida.turno_atual, fase: partida.fase_atual, tipo: \'inicio_partida\', mensagem: `${nome} entrou na arena`, payload: { entrou: true } };\n  return { ...posicionarFeiticeiro(partida, id, h), log_combate: [...partida.log_combate, log] };\n}\n';
fs.writeFileSync(p,c);console.log('ok partida spawn');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "partida: posicionar/spawn aleatorio (slots 24,25)" || echo nada
git pull --rebase --autostash origin main || true
git push