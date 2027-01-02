export interface PlanoBot{acao:string;peso:number}
export interface CtxBot{distancia:number;eaPct:number}
export function heuristicaPersonagem(p:string,ctx:CtxBot):PlanoBot{const n=p.toLowerCase();if(n.includes('megumi'))return ctx.distancia>1?{acao:'invocar_shikigami',peso:0.8}:{acao:'ataque_basico',peso:0.6};if(n.includes('nobara'))return ctx.eaPct>0.3?{acao:'atirar_prego',peso:0.8}:{acao:'grampo',peso:0.6};if(n.includes('nanami'))return ctx.eaPct>0.5?{acao:'proporcao_7_3',peso:0.9}:{acao:'ataque_basico',peso:0.5};return{acao:'ataque_basico',peso:0.5}}
