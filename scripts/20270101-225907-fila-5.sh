cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/turno.ts || { echo "FALTA turno $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/turno.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  // --- Decrementar duração global ---","  // --- Dreno de EA por condicoes ativas (Slot 10) ---\n  for (const id of ['p1', 'p2'] as IdJogador[]) {\n    const j = jogadores[id];\n    let ea = j.ea_atual;\n    const mantidos: typeof j.status_ativos = [];\n    for (const st of j.status_ativos) {\n      const custo = typeof st.custo_manutencao_ea === 'number' ? st.custo_manutencao_ea : 0;\n      if (custo > 0 && ea < custo) {\n        logs.push({ turno: partida.turno_atual, fase: 'resolucao', tipo: 'status', mensagem: `${st.nome} expurgada (EA insuficiente)`, autor: id });\n        continue;\n      }\n      if (custo > 0) { ea = Math.max(0, ea - custo); }\n      mantidos.push(st);\n    }\n    if (mantidos.length !== j.status_ativos.length || ea !== j.ea_atual) {\n      jogadores = { ...jogadores, [id]: { ...j, ea_atual: ea, status_ativos: mantidos } };\n    }\n  }\n\n  // --- Decrementar duração global ---");
fs.writeFileSync(p,c);console.log('ok turno dreno');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "turno: dreno EA de condicoes + expurgo (slot 10)" || echo nada
git pull --rebase --autostash origin main || true
git push