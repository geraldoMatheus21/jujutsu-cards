cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/botPov.ts <<'EOF'
import{hexDistance,hexLoS,type Hex}from'./hexGrid';
export interface PercepcaoBot{olhos:Hex;raioVisao:number;raioEa:number;bloqueados:Set<string>}
export function visivelParaBot(p:PercepcaoBot,alvo:Hex):boolean{if(hexDistance(p.olhos,alvo)<=p.raioVisao&&hexLoS(p.olhos,alvo,p.bloqueados))return true;return hexDistance(p.olhos,alvo)<=p.raioEa}
export function alvosVisiveis(p:PercepcaoBot,alvos:Array<{id:string;hex:Hex}>):string[]{return alvos.filter(a=>visivelParaBot(p,a.hex)).map(a=>a.id)}
EOF
cat > src/engine/botHeuristicas.ts <<'EOF'
export interface PlanoBot{acao:string;peso:number}
export interface CtxBot{distancia:number;eaPct:number}
export function heuristicaPersonagem(p:string,ctx:CtxBot):PlanoBot{const n=p.toLowerCase();if(n.includes('megumi'))return ctx.distancia>1?{acao:'invocar_shikigami',peso:0.8}:{acao:'ataque_basico',peso:0.6};if(n.includes('nobara'))return ctx.eaPct>0.3?{acao:'atirar_prego',peso:0.8}:{acao:'grampo',peso:0.6};if(n.includes('nanami'))return ctx.eaPct>0.5?{acao:'proporcao_7_3',peso:0.9}:{acao:'ataque_basico',peso:0.5};return{acao:'ataque_basico',peso:0.5}}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "bot: POV + heuristicas (slots 47-48)" || echo nada
git pull --rebase --autostash origin main || true
git push