#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/condicao.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{IdJogador}from'../types/game';
export type TipoQuebra='pv_alvo_zerado'|'barreira_zerada'|'ea_conjurador_zerada'|'partida_encerrada'|'nunca';
export const TIPOS_QUEBRA:readonly TipoQuebra[]=['pv_alvo_zerado','barreira_zerada','ea_conjurador_zerada','partida_encerrada','nunca'];
export interface CondicaoQuebra{tipo:TipoQuebra;alvo_id?:IdJogador}
export interface CartaCondicao{id:string;nome:string;descricao?:string;duracao_rodadas:number;modificadores_globais:Record<string,number>;condicao_quebra?:CondicaoQuebra}
export interface CondicaoAtiva{id:string;nome:string;conjurador:IdJogador;duracao_restante:number;modificadores_globais:Record<string,number>;condicao_quebra?:CondicaoQuebra}
export interface CondicaoEstado{ativas:CondicaoAtiva[]}
export interface ContextoCondicao{partida_encerrada:boolean;pv_jogadores:Record<IdJogador,number>;ea_jogadores:Record<IdJogador,number>;tem_barreira:Record<IdJogador,boolean>}
export interface ResultadoAtivacao{ok:boolean;motivo?:string;estado:CondicaoEstado;condicao?:CondicaoAtiva}
export interface ResultadoInicioTurno{estado:CondicaoEstado;removidas:CondicaoAtiva[]}
export interface ResultadoFimTurno{estado:CondicaoEstado;expiradas:CondicaoAtiva[]}
export const estadoCondicaoVazio=():CondicaoEstado=>({ativas:[]});
export const tipoQuebraValido=(t:string):t is TipoQuebra=>(TIPOS_QUEBRA as readonly string[]).includes(t);
export function normalizarCartaCondicao(raw:unknown):CartaCondicao|null{if(!raw||typeof raw!=='object')return null;const r=raw as Record<string,unknown>;const id=typeof r.id==='string'&&r.id?r.id:null;if(!id)return null;const du=typeof r.duracao_rodadas==='number'?r.duracao_rodadas:NaN;if(!Number.isFinite(du)||du<0)return null;const mods:Record<string,number>={};if(r.modificadores_globais&&typeof r.modificadores_globais==='object')for(const[k,v]of Object.entries(r.modificadores_globais as Record<string,unknown>)){if(typeof v==='number'&&Number.isFinite(v))mods[k]=v;else if(typeof v==='boolean')mods[k]=v?1:0}let q:CondicaoQuebra|undefined;if(r.condicao_quebra&&typeof r.condicao_quebra==='object'){const qq=r.condicao_quebra as Record<string,unknown>;if(typeof qq.tipo==='string'&&tipoQuebraValido(qq.tipo)){q={tipo:qq.tipo};if(qq.alvo_id==='p1'||qq.alvo_id==='p2')q.alvo_id=qq.alvo_id}}return{id,nome:typeof r.nome==='string'&&r.nome?r.nome:id,descricao:typeof r.descricao==='string'?r.descricao:undefined,duracao_rodadas:du,modificadores_globais:mods,condicao_quebra:q}}
export function podeAtivar(e:CondicaoEstado,c:CartaCondicao):{ok:boolean;motivo?:string}{if(!Number.isFinite(c.duracao_rodadas)||c.duracao_rodadas<0)return{ok:false,motivo:'duracao_invalida'};if(e.ativas.some(a=>a.id===c.id))return{ok:false,motivo:'ja_ativa'};return{ok:true}}
export function ativar(e:CondicaoEstado,c:CartaCondicao,cj:IdJogador):ResultadoAtivacao{const k=podeAtivar(e,c);if(!k.ok)return{ok:false,motivo:k.motivo,estado:e};const cd:CondicaoAtiva={id:c.id,nome:c.nome,conjurador:cj,duracao_restante:c.duracao_rodadas,modificadores_globais:{...c.modificadores_globais},condicao_quebra:c.condicao_quebra?{...c.condicao_quebra}:undefined};return{ok:true,estado:{ativas:[...e.ativas,cd]},condicao:cd}}
export function verificarQuebra(c:CondicaoAtiva,ctx:ContextoCondicao):boolean{const q=c.condicao_quebra;if(!q)return false;if(q.tipo==='partida_encerrada')return ctx.partida_encerrada;if(q.tipo==='pv_alvo_zerado')return q.alvo_id?(ctx.pv_jogadores[q.alvo_id]??1)<=0:false;if(q.tipo==='barreira_zerada')return q.alvo_id?ctx.tem_barreira[q.alvo_id]===false:false;if(q.tipo==='ea_conjurador_zerada')return(ctx.ea_jogadores[c.conjurador]??1)<=0;return false}
export function aplicarInicioTurno(e:CondicaoEstado,ctx:ContextoCondicao):ResultadoInicioTurno{const rm:CondicaoAtiva[]=[];const at:CondicaoAtiva[]=[];for(const c of e.ativas){if(verificarQuebra(c,ctx))rm.push(c);else at.push(c)}return{estado:{ativas:at},removidas:rm}}
export function aplicarFimTurno(e:CondicaoEstado):ResultadoFimTurno{const ex:CondicaoAtiva[]=[];const at:CondicaoAtiva[]=[];for(const c of e.ativas){if(c.duracao_restante===0){at.push(c);continue}const n=c.duracao_restante-1;if(n<=0)ex.push({...c,duracao_restante:0});else at.push({...c,duracao_restante:n})}return{estado:{ativas:at},expiradas:ex}}
export function modificadoresAgregados(e:CondicaoEstado):Record<string,number>{const o:Record<string,number>={};for(const c of e.ativas)for(const[k,v]of Object.entries(c.modificadores_globais))o[k]=(o[k]??0)+v;return o}
export const condicoesAtivas=(e:CondicaoEstado):CondicaoAtiva[]=>e.ativas.map(c=>({...c,modificadores_globais:{...c.modificadores_globais},condicao_quebra:c.condicao_quebra?{...c.condicao_quebra}:undefined}));
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"