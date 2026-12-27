#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/components/FeedbackRecurso.tsx";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import React from'react';
export const CORES_PV={dano:'#d32f2f',cura:'#388e3c'}as const;
export const CORES_EA={gasto:'#4527a0',ganho:'#00bcd4'}as const;
export type NivelBarreira=0|1|2|3|4;
export const CORES_BARREIRA:Record<NivelBarreira,string>={0:'transparent',1:'#4fc3f7',2:'#10b981',3:'#ffb300',4:'#ad1457'};
export const NOMES_BARREIRA:Record<NivelBarreira,string>={0:'Sem barreira',1:'Azul-claro',2:'Esmeralda',3:'Âmbar',4:'Carmesim'};
export type TipoDelta='pv_dano'|'pv_cura'|'ea_gasto'|'ea_ganho';
export interface FeedbackDelta{id:string;tipo:TipoDelta;valor:number}
export interface BadgeDeltaProps{tipo:TipoDelta;valor:number;rotulo?:string;destaque?:boolean}
export interface BadgeBarreiraProps{nivel:NivelBarreira;variante?:'fundo'|'borda'}
export interface FeedbackRecursoProps{deltas:FeedbackDelta[];limite?:number;nivel_barreira?:NivelBarreira;titulo?:string}
export function corBarreiraPorNivel(n:number):string{return n===0?CORES_BARREIRA[0]:n===1?CORES_BARREIRA[1]:n===2?CORES_BARREIRA[2]:n===3?CORES_BARREIRA[3]:n===4?CORES_BARREIRA[4]:CORES_BARREIRA[0]}
export function corPorTipo(t:TipoDelta):string{if(t==='pv_dano')return CORES_PV.dano;if(t==='pv_cura')return CORES_PV.cura;if(t==='ea_gasto')return CORES_EA.gasto;return CORES_EA.ganho}
export function bordaBarreira(n:number):string{const c=corBarreiraPorNivel(n);return c==='transparent'?'none':`2px solid ${c}`}
const lP=(t:TipoDelta)=>t==='pv_dano'||t==='pv_cura'?'PV':'EA';
const sP=(t:TipoDelta)=>t==='pv_dano'||t==='ea_gasto'?'−':'+';
export const FEEDBACK_KEYFRAMES_CSS=`@keyframes feedback-fadein{from{opacity:0;transform:translateY(-6px)}to{opacity:1;transform:translateY(0)}}@keyframes feedback-pulse{0%,100%{box-shadow:0 0 0 0 rgba(255,255,255,0.55)}50%{box-shadow:0 0 10px 5px rgba(255,255,255,0.25)}}`;
export function BadgeDelta({tipo,valor,rotulo,destaque=false}:BadgeDeltaProps):React.ReactElement{const cor=corPorTipo(tipo);const s=sP(tipo);const l=rotulo??lP(tipo);const an=destaque?'feedback-fadein 0.35s ease-out, feedback-pulse 1s ease-in-out 2':'feedback-fadein 0.35s ease-out';return(<span className="badge-delta" style={{display:'inline-flex',alignItems:'center',gap:6,padding:'2px 8px',borderRadius:4,background:cor,color:'#fff',fontSize:12,fontWeight:'bold',fontFamily:'monospace',animation:an}} title={`${l} ${s}${valor.toFixed(2)}`}><span style={{opacity:0.85}}>{l}</span><span>{s}{valor.toFixed(2)}</span></span>)}
export function BadgeBarreira({nivel,variante='fundo'}:BadgeBarreiraProps):React.ReactElement|null{if(nivel===0)return null;const cor=corBarreiraPorNivel(nivel);const nm=NOMES_BARREIRA[nivel];if(variante==='borda')return(<span className="badge-barreira" style={{display:'inline-flex',alignItems:'center',gap:4,padding:'2px 8px',borderRadius:4,border:`2px solid ${cor}`,color:cor,background:'transparent',fontSize:11,fontWeight:'bold',fontFamily:'monospace'}}>Barreira Nv {nivel} · {nm}</span>);return(<span className="badge-barreira" style={{display:'inline-flex',alignItems:'center',gap:4,padding:'2px 8px',borderRadius:4,background:cor,color:'#fff',fontSize:11,fontWeight:'bold',fontFamily:'monospace'}}>Barreira Nv {nivel} · {nm}</span>)}
export function FeedbackRecurso({deltas,limite=10,nivel_barreira,titulo}:FeedbackRecursoProps):React.ReactElement|null{const vis=deltas.length>limite?deltas.slice(-limite):deltas;const temB=typeof nivel_barreira==='number'&&nivel_barreira>0;if(vis.length===0&&!temB&&!titulo)return null;return(<div className="feedback-recurso" style={{display:'flex',flexWrap:'wrap',gap:6,alignItems:'center',padding:6,border:'1px solid #333',borderRadius:4,background:'#111',fontFamily:'monospace'}}><style>{FEEDBACK_KEYFRAMES_CSS}</style>{titulo&&<span style={{fontSize:11,color:'#888',marginRight:4}}>{titulo}</span>}{vis.map(d=><BadgeDelta key={d.id} tipo={d.tipo} valor={d.valor}/>)}{temB&&nivel_barreira!==undefined&&<BadgeBarreira nivel={nivel_barreira}/>}</div>)}
export default FeedbackRecurso;
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"