cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/types/game.ts || { echo "FALTA types/game $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/types/game.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("  alma_segmentos?: number;\n\n  // Switch EA","  alma_segmentos?: number;\n  dominio_simples?: { carga: number; turnos: number; ativo: boolean } | null;\n  amplificacao?: { ativa: boolean; usada: boolean; grau: number } | null;\n  dedo_sukuna?: { consumidos: number; ultimo_round: number; possessao_restante: number } | null;\n  inventario_sombra?: string[];\n\n  // Switch EA");
rep("  ecos_pendentes?: EcoPendente[];\n  posicao_hex?:","  ecos_pendentes?: EcoPendente[];\n  dominio?: { arquetipo: 1 | 2 | 3; ativo: boolean; turnos: number; alvos: string[]; custo_ea: number } | null;\n  barreiras_v2?: Array<{ dono: string; tipo: string; hp_max: number; hp_atual: number; ativa: boolean; nivel: number }>;\n  posicao_hex?:");
fs.writeFileSync(p,c);console.log('ok types sistemas');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "types: campos dos sistemas (dominio, simples, amplif, dedo, sombra)" || echo nada
git pull --rebase --autostash origin main || true
git push