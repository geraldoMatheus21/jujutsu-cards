cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/turno.ts || { echo "FALTA turno $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/turno.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("    fase_atual: 'inicio',\n    vencedor,\n    encerrada,\n  };","    fase_atual: 'inicio',\n    vencedor,\n    encerrada,\n    pontos_movimento: pontosMovimentoDoTurno(partida.turno_atual),\n  };");
fs.writeFileSync(p,c);console.log('ok turno pontos_movimento');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "turno: seta pontos_movimento no inicio (slot 09)" || echo nada
git pull --rebase --autostash origin main || true
git push