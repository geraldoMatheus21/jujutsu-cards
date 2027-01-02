cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/turno.ts || { echo "FALTA turno $(pwd)"; ls -a; exit 1; }
grep -q 'tickSistemasTurno' src/engine/turno.ts && { echo 'JA: tickSistemasTurno'; exit 0; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/turno.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  partida = processarEcosPendentes(partida);","  partida = processarEcosPendentes(partida);\n  partida = tickSistemasTurno(partida);");
c+='\n\nexport function tickSistemasTurno(partida: PartidaEstado): PartidaEstado {\n  const tick = (x: JogadorEstado): JogadorEstado => {\n    let n = x;\n    if (n.dominio_simples && n.dominio_simples.ativo) {\n      const t = n.dominio_simples.turnos + 1;\n      n = { ...n, dominio_simples: t > 5 ? null : { ...n.dominio_simples, turnos: t } };\n    }\n    if (n.dedo_sukuna && n.dedo_sukuna.possessao_restante > 0) {\n      n = { ...n, dedo_sukuna: { ...n.dedo_sukuna, possessao_restante: n.dedo_sukuna.possessao_restante - 1 } };\n    }\n    return n;\n  };\n  return { ...partida, jogadores: { p1: tick(partida.jogadores.p1), p2: tick(partida.jogadores.p2) }, ...(partida.dominio && partida.dominio.ativo ? { dominio: { ...partida.dominio, turnos: partida.dominio.turnos + 1 } } : {}) };\n}\n';
fs.writeFileSync(p,c);console.log('ok turno tick');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "turno: tick dos sistemas (dominio simples, dedo)" || echo nada
git pull --rebase --autostash origin main || true
git push