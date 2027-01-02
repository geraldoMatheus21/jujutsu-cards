cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/turno.ts || { echo "FALTA turno $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/turno.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  // --- 4b. Regeneracao passiva de EA ---\n  const _regenEA = Math.max(1, Math.round(novo_jogador.ea_max * 0.05));\n  if (novo_jogador.ea_atual < novo_jogador.ea_max) {\n    novo_jogador = { ...novo_jogador, ea_atual: Math.min(novo_jogador.ea_max, novo_jogador.ea_atual + _regenEA) };\n    logs.push({ turno: partida.turno_atual, fase: 'inicio', tipo: 'ea_ganho', mensagem: `Regeneração de EA: +${_regenEA}`, autor: jogador_id, payload: { ganho: _regenEA } });\n  }","  // --- 4b. Regeneracao passiva de EA (Slot 14: so com switch ON) ---\n  if (novo_jogador.estado_foguinho === 'ON' && novo_jogador.ea_atual < novo_jogador.ea_max) {\n    const _regenEA = Math.max(1, Math.round(novo_jogador.ea_max * 0.05));\n    const _eaAntes = novo_jogador.ea_atual;\n    novo_jogador = { ...novo_jogador, ea_atual: Math.min(novo_jogador.ea_max, novo_jogador.ea_atual + _regenEA) };\n    const _deltaEA = novo_jogador.ea_atual - _eaAntes;\n    logs.push({ turno: partida.turno_atual, fase: 'inicio', tipo: 'ea_ganho', mensagem: `Regeneração de EA: +${_deltaEA}`, autor: jogador_id, payload: { ganho: _deltaEA, ea_antes: _eaAntes, ea_depois: novo_jogador.ea_atual } });\n  }");
fs.writeFileSync(p,c);console.log('ok turno regen ON');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "turno: regen EA so com switch ON + delta (slot 14)" || echo nada
git pull --rebase --autostash origin main || true
git push