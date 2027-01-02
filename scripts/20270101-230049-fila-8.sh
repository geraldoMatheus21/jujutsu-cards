cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/reacao.ts || { echo "FALTA reacao $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='src/engine/reacao.ts';
let c=fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n');
try{
const rep=(a,b)=>{if(!c.includes(a))throw new Error('ancora: '+a.slice(0,40));c=c.split(a).join(b)};
rep("export interface ContextoReacao{gatilho:GatilhoReacao;dano_bruto:number;ea_defensor:number;ea_mult_defensor:number}","export interface ContextoReacao{gatilho:GatilhoReacao;dano_bruto:number;ea_defensor:number;ea_mult_defensor:number;origem?:'ataque_basico'|'arte_marcial'|'tecnica'|'condicao'|'outro'}");
rep("if(!cartaReageAo(c,ctx.gatilho))return{ok:false,motivo:'gatilho_nao_compativel',custo_efetivo:co};","if(!cartaReageAo(c,ctx.gatilho))return{ok:false,motivo:'gatilho_nao_compativel',custo_efetivo:co};if(ctx.origem!==undefined&&ctx.origem!=='ataque_basico'&&ctx.origem!=='arte_marcial')return{ok:false,motivo:'reacao_sem_pareamento',custo_efetivo:co};");
fs.writeFileSync(p,c);console.log('ok reacao pareamento');
}catch(e){console.log('SKIP: '+e.message)}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "reacao: pareamento com ataque_basico/arte_marcial (slot 06)" || echo nada
git pull --rebase --autostash origin main || true
git push