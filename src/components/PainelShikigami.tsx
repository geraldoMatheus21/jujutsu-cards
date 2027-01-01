import React from'react';
import type{JogadorEstado,IdJogador}from'../types/game';
import type{ShikigamiToken}from'../engine/shikigami';
const temM=(j:JogadorEstado)=>(j.ficha.schema_slots['8_vocacao']??[]).includes('Mestre de Shikigami');
export const deveRenderizarPainel=(inv:JogadorEstado,ts:ShikigamiToken[]):boolean=>{if(!temM(inv))return false;return ts.some(t=>t.invocador===inv.id_jogador)};
export interface PainelShikigamiProps{invocador:JogadorEstado;tokens:ShikigamiToken[];custo_ea_mult?:number;onAtacar?:(t:ShikigamiToken)=>void;onFarejar?:(t:ShikigamiToken)=>void;onChoque?:(t:ShikigamiToken)=>void;onMorder?:(t:ShikigamiToken)=>void;onRecolher?:(t:ShikigamiToken)=>void;disabled?:boolean}
export function PainelShikigami({invocador,tokens,custo_ea_mult=1,onAtacar,onFarejar,onChoque,onMorder,onRecolher,disabled=false}:PainelShikigamiProps):React.ReactElement|null{
const meus=tokens.filter(t=>t.invocador===(invocador.id_jogador as IdJogador));
if(!temM(invocador)||meus.length===0)return null;
const box:React.CSSProperties={padding:8,border:'1px solid #555',borderRadius:6,background:'#1a1a1a',color:'#eee',fontFamily:'monospace'};
const tok:React.CSSProperties={border:'1px solid #444',borderRadius:4,padding:8,marginBottom:6,background:'#222'};
const bb:React.CSSProperties={padding:'4px 10px',border:'none',borderRadius:4,fontSize:11,cursor:'pointer',fontWeight:'bold'};
return(<div className="painel-shikigami" style={box}>
<div style={{fontSize:12,color:'#4fc3f7',fontWeight:'bold',marginBottom:8,display:'flex',justifyContent:'space-between'}}><span>Shikigamis ({meus.length})</span><span style={{fontSize:10,color:'#888'}}>{invocador.ficha.name}</span></div>
{meus.map(t=>{const ce=t.custo_manutencao_ea_turno*custo_ea_mult;const cm=ce!==t.custo_manutencao_ea_turno;const pa=!disabled&&t.pv_atual>0;const pr=!disabled;
return(<div key={t.id} style={tok}>
<div style={{display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:4,fontSize:12}}><strong style={{fontSize:12}}>{t.nome}</strong><span style={{fontSize:11,color:'#bbb'}}>DEF {t.def}</span></div>
<div style={{fontSize:11,color:'#bbb'}}>PV {t.pv_atual}/{t.pv_max} · Dano base {t.dano_base} · {t.turnos_em_campo} turno{t.turnos_em_campo!==1?'s':''}</div>
<div style={{fontSize:11,color:'#bbb',marginTop:4}}>Manutenção: <strong style={{color:'#ffb300'}}>{ce.toFixed(2)} EA/turno</strong>{cm&&<span style={{color:'#888',marginLeft:4}}>(base {t.custo_manutencao_ea_turno}, Mugen -{((1-custo_ea_mult)*100).toFixed(0)}%)</span>}</div>
<div style={{marginTop:6}}>
<button type="button" onClick={()=>onAtacar?.(t)} disabled={!pa} style={{...bb,background:pa?'#1e88e5':'#555',color:'#fff',cursor:pa?'pointer':'not-allowed',opacity:pa?1:0.5}}>Atacar</button>
{t.id==='sh-cao-divino'&&<button type="button" onClick={()=>onFarejar?.(t)} disabled={!pa} style={{...bb,background:'#388e3c',color:'#fff',marginLeft:6}}>Farejar</button>}
{t.id==='sh-nue'&&<button type="button" onClick={()=>onChoque?.(t)} disabled={!pa} style={{...bb,background:'#4527a0',color:'#fff',marginLeft:6}}>Choque</button>}
{t.id==='sh-orochi'&&<button type="button" onClick={()=>onMorder?.(t)} disabled={!pa} style={{...bb,background:'#388e3c',color:'#fff',marginLeft:6}}>Morder</button>}
<button type="button" onClick={()=>onRecolher?.(t)} disabled={!pr} style={{...bb,background:'#666',color:'#fff',marginLeft:6,opacity:pr?1:0.5,cursor:pr?'pointer':'not-allowed'}}>Recolher</button>
</div></div>)})}
</div>)}
export default PainelShikigami;
