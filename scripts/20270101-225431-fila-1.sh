cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/types/game.ts || { echo "FALTA game.ts $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/types/game.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  ea_atual: number;\n  ea_max: number;\n\n  // Switch EA","  ea_atual: number;\n  ea_max: number;\n  /** Alma em 4 segmentos (Slot 12) — derivado de pv_atual/pv_max. */\n  alma_segmentos?: number;\n\n  // Switch EA");
rep("  encerrada: boolean;\n  distancia?: number;\n  posicao_hex?:","  encerrada: boolean;\n  distancia?: number;\n  /** Cadencia de movimento 3-3-3-5 (Slot 09). */\n  pontos_movimento?: number;\n  posicao_hex?:");
c+='\n\n// ============================================================\n// Alma em 4 segmentos (Slot 12)\n// ============================================================\n\nexport function segmentosAlma(pv_atual: number, pv_max: number): number {\n  if (pv_max <= 0 || pv_atual <= 0) return 0;\n  return Math.min(4, Math.max(1, Math.ceil((pv_atual / pv_max) * 4)));\n}\n\nexport function almaPct(pv_atual: number, pv_max: number): number {\n  if (pv_max <= 0) return 0;\n  return Math.max(0, Math.min(1, pv_atual / pv_max));\n}\n';
fs.writeFileSync(p,c);console.log('ok game.ts');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "types: alma 4 segmentos + pontos_movimento (09,12)" || echo nada
git pull --rebase --autostash origin main || true
git push