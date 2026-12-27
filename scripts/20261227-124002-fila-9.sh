#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/components/ModalReacao.tsx";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import React,{useEffect,useRef}from'react';
import type{CartaReacao,CartaReacaoResolvida,GatilhoReacao}from'../engine/reacao';
export const temReacaoAtivavel=(cs:CartaReacaoResolvida[]):boolean=>cs.some(c=>c.pode_usar);
const fmtG=(g:GatilhoReacao)=>g==='ao_receber_ataque_corpo_a_corpo'?'ataque corpo-a-corpo recebido':g==='ao_sofrer_tecnica_ea'?'técnica de EA recebida':'barreira quebrada';
const descE=(c:CartaReacao)=>{if(c.efeito==='esquiva')return'Esquiva — zera o dano';if(c.efeito==='reducao'){const p=c.reducao_pct??0;const f=c.reducao_fixa??0;return f>0?`Redução ${(p*100).toFixed(0)}% - ${f.toFixed(2)}`:`Redução ${(p*100).toFixed(0)}%`}return`Contra-golpe ${(c.contra_dano??0).toFixed(2)}`};
export interface ModalReacaoProps{aberto:boolean;gatilho:GatilhoReacao;dano_bruto:number;cartas:CartaReacaoResolvida[];ea_defensor:number;onAtivar:(c:CartaReacao)=>void;onDeixarPassar:()=>void}
export function ModalReacao({aberto,gatilho,dano_bruto,cartas,ea_defensor,onAtivar,onDeixarPassar}:ModalReacaoProps):React.ReactElement|null{
const tem=temReacaoAtivavel(cartas);const ref=useRef(false);
useEffect(()=>{if(aberto&&!tem&&!ref.current){ref.current=true;onDeixarPassar()}if(!aberto)ref.current=false},[aberto,tem,onDeixarPassar]);
if(!aberto)return null;if(!tem)return null;
const ov:React.CSSProperties={position:'fixed',inset:0,background:'rgba(0,0,0,0.75)',display:'flex',alignItems:'center',justifyContent:'center',zIndex:1000};
const mo:React.CSSProperties={background:'#1a1a1a',color:'#eee',border:'1px solid #555',borderRadius:8,padding:16,maxWidth:480,width:'92%',fontFamily:'monospace',boxShadow:'0 8px 32px rgba(0,0,0,0.8)'};
const row=(p:boolean):React.CSSProperties=>({border:`1px solid ${p?'#1e88e5':'#444'}`,borderRadius:6,padding:10,marginBottom:8,background:p?'rgba(30,136,229,0.12)':'#222',opacity:p?1:0.65});
const bAt=(p:boolean):React.CSSProperties=>({padding:'6px 12px',border:'none',borderRadius:4,background:p?'#1e88e5':'#555',color:'#fff',cursor:p?'pointer':'not-allowed',fontWeight:'bold',fontSize:12,marginTop:6});
return(<div style={ov} role="dialog" aria-modal="true"><div style={mo}>
<div style={{marginBottom:12,fontSize:14}}><strong>Reação disponível</strong><div style={{fontSize:12,color:'#aaa',marginTop:4}}>{fmtG(gatilho)}</div></div>
<div style={{display:'flex',justifyContent:'space-between',fontSize:12,color:'#bbb',marginBottom:12}}><span>Dano bruto: {dano_bruto.toFixed(2)}</span><span>EA: {ea_defensor.toFixed(2)}</span></div>
{cartas.map(c=><div key={c.carta.id} style={row(c.pode_usar)}>
<div style={{display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:4}}><strong style={{fontSize:13}}>{c.carta.nome}</strong><span style={{fontSize:11,color:c.pode_usar?'#4fc3f7':'#f44336'}}>EA: {c.custo_efetivo.toFixed(2)}</span></div>
<div style={{fontSize:11,color:'#bbb'}}>{descE(c.carta)}</div>
{!c.pode_usar&&c.motivo&&<div style={{fontSize:11,color:'#f44336',marginTop:4}}>{c.motivo}</div>}
<button type="button" disabled={!c.pode_usar} onClick={()=>onAtivar(c.carta)} style={bAt(c.pode_usar)}>Ativar Reação</button>
</div>)}
<button type="button" onClick={onDeixarPassar} style={{padding:'8px 16px',border:'1px solid #888',borderRadius:4,background:'transparent',color:'#eee',cursor:'pointer',fontSize:13,width:'100%',marginTop:4}}>Deixar Passar</button>
</div></div>)}
export default ModalReacao;
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"