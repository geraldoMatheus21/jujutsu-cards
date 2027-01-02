export type GatilhoReacao='ao_receber_ataque_corpo_a_corpo'|'ao_sofrer_tecnica_ea'|'ao_quebrar_barreira';
export const GATILHOS:readonly GatilhoReacao[]=['ao_receber_ataque_corpo_a_corpo','ao_sofrer_tecnica_ea','ao_quebrar_barreira'];
export type EfeitoReacao='esquiva'|'reducao'|'contra-golpe';
export const EFEITOS:readonly EfeitoReacao[]=['esquiva','reducao','contra-golpe'];
export interface CartaReacao{id:string;nome:string;gatilhos:GatilhoReacao[];custo_ea:number;efeito:EfeitoReacao;reducao_pct?:number;reducao_fixa?:number;contra_dano?:number;contra_pct?:number;deixa_passar_dano?:boolean}
export interface ContextoReacao{gatilho:GatilhoReacao;dano_bruto:number;ea_defensor:number;ea_mult_defensor:number;origem?:'ataque_basico'|'arte_marcial'|'tecnica'|'condicao'|'outro'}
export interface CartaReacaoResolvida{carta:CartaReacao;custo_efetivo:number;pode_usar:boolean;motivo?:string}
export interface ResultadoReacao{dano_bruto_apos:number;contra_dano:number;custo_ea_gasto:number;resumo:string}
export const gatilhoValido=(g:string):g is GatilhoReacao=>(GATILHOS as readonly string[]).includes(g);
export const efeitoValido=(e:string):e is EfeitoReacao=>(EFEITOS as readonly string[]).includes(e);
export function normalizarCartaReacao(raw:unknown):CartaReacao|null{if(!raw||typeof raw!=='object')return null;const r=raw as Record<string,unknown>;const id=typeof r.id==='string'&&r.id?r.id:null;if(!id)return null;if(!Array.isArray(r.gatilhos))return null;const gs:GatilhoReacao[]=[];for(const g of r.gatilhos)if(typeof g==='string'&&gatilhoValido(g))gs.push(g);if(!gs.length)return null;if(typeof r.efeito!=='string'||!efeitoValido(r.efeito))return null;return{id,nome:typeof r.nome==='string'&&r.nome?r.nome:id,gatilhos:gs,custo_ea:typeof r.custo_ea==='number'?r.custo_ea:0,efeito:r.efeito,reducao_pct:typeof r.reducao_pct==='number'?r.reducao_pct:undefined,reducao_fixa:typeof r.reducao_fixa==='number'?r.reducao_fixa:undefined,contra_dano:typeof r.contra_dano==='number'?r.contra_dano:undefined,deixa_passar_dano:typeof r.deixa_passar_dano==='boolean'?r.deixa_passar_dano:undefined}}
export const cartaReageAo=(c:CartaReacao,g:GatilhoReacao)=>c.gatilhos.includes(g);
export const custoEfetivo=(c:CartaReacao,m:number)=>Math.max(0,c.custo_ea*m);
export function podeUsar(c:CartaReacao,ctx:ContextoReacao):{ok:boolean;motivo?:string;custo_efetivo:number}{const co=custoEfetivo(c,ctx.ea_mult_defensor);if(!cartaReageAo(c,ctx.gatilho))return{ok:false,motivo:'gatilho_nao_compativel',custo_efetivo:co};if(ctx.origem!==undefined&&ctx.origem!=='ataque_basico'&&ctx.origem!=='arte_marcial')return{ok:false,motivo:'reacao_sem_pareamento',custo_efetivo:co};if(ctx.ea_defensor<co)return{ok:false,motivo:`ea_insuficiente (necessário=${co.toFixed(2)}, atual=${ctx.ea_defensor.toFixed(2)})`,custo_efetivo:co};return{ok:true,custo_efetivo:co}}
export const listarReacoesValidas=(cs:CartaReacao[],ctx:ContextoReacao):CartaReacaoResolvida[]=>cs.map(c=>{const k=podeUsar(c,ctx);return{carta:c,custo_efetivo:k.custo_efetivo,pode_usar:k.ok,motivo:k.motivo}});
export const reacoesAtivaveis=(cs:CartaReacao[],ctx:ContextoReacao)=>cs.filter(c=>podeUsar(c,ctx).ok);
export function aplicarReacao(c:CartaReacao,ctx:ContextoReacao):ResultadoReacao{const co=custoEfetivo(c,ctx.ea_mult_defensor);const b=Math.max(0,ctx.dano_bruto);let d=b;let ct=0;let rs=`${c.nome}: ${c.efeito}`;if(c.efeito==='esquiva'){d=0;rs=`${c.nome}: ESQUIVA`}else if(c.efeito==='reducao'){const p=Math.max(0,Math.min(1,c.reducao_pct??0));const fx=Math.max(0,c.reducao_fixa??0);d=Math.max(0,b*(1-p)-fx);rs=`${c.nome}: REDUÇÃO ${(p*100).toFixed(0)}%`}else{ct=Math.max(0,c.contra_pct?c.contra_pct*b:(c.contra_dano??0));if(c.deixa_passar_dano===false)d=0;rs=`${c.nome}: CONTRA-GOLPE ${ct.toFixed(2)}`}return{dano_bruto_apos:d,contra_dano:ct,custo_ea_gasto:co,resumo:rs}}
export function aplicarPrimeiraValida(cs:CartaReacao[],ctx:ContextoReacao):{carta:CartaReacao;resultado:ResultadoReacao}|null{for(const c of cs)if(podeUsar(c,ctx).ok)return{carta:c,resultado:aplicarReacao(c,ctx)};return null}

// ============================================================
// Slot 07 — reação em duas etapas (pré-dano) + filtro pela mão
// ============================================================
export type EtapaReacao = 'pre_dano' | 'pos_dano';

export interface JanelaReacao {
  gatilho: GatilhoReacao;
  dano_bruto: number;
  etapa: EtapaReacao;
}

export function abrirJanelaPreDano(gatilho: GatilhoReacao, dano_bruto: number): JanelaReacao {
  return { gatilho, dano_bruto, etapa: 'pre_dano' };
}

/** Só as cartas da mão que satisfazem custo e gatilho (Slot 07). */
export const reacoesDaMao = (mao: CartaReacao[], ctx: ContextoReacao): CartaReacaoResolvida[] =>
  listarReacoesValidas(mao, ctx).filter((r) => r.pode_usar);
