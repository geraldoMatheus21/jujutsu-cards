import React,{useEffect,useMemo,useRef,useState}from'react';
import{ReguaDistancia}from'./ReguaDistancia';
import{TabuleiroHex}from'./TabuleiroHex';
import{avancar,recuar}from'../engine/posicionamento';
import{ModalReacao,temReacaoAtivavel}from'./ModalReacao';
import{PainelShikigami}from'./PainelShikigami';
import{ArenaLayout}from'./ArenaLayout';
import{TopoArena}from'./TopoArena';
import{ColunaDireita}from'./ColunaDireita';
import{ZoomControles}from'./ZoomControles';
import{PainelAtributos}from'./PainelAtributos';
import{CartaoFeiticeiro}from'./CartaoFeiticeiro';
import{ModalFimPartida}from'./ModalFimPartida';
import{FeedbackRecurso,bordaBarreira,type FeedbackDelta,type NivelBarreira}from'./FeedbackRecurso';
import{toggleSwitch,type Personagem}from'../engine/switchEa';
import{executarAcaoTatico,executarTurnoTatico,type PartidaTatica,type IntegradorDeps}from'../engine/integradorTatico';
import{estadoShikigamiVazio,type ShikigamiSeed}from'../engine/shikigami';
import{estadoCondicaoVazio,ativar as ativarCondicao,modificadoresAgregados}from'../engine/condicao';
import{cartasCondicaoDoRules}from'../engine/condicaoRules';
import{executarTurnoBotComFallback,type BotExecDeps}from'../engine/botIaFallbacks';
import{listarReacoesValidas,aplicarReacao,type CartaReacao,type ContextoReacao,type GatilhoReacao}from'../engine/reacao';
import{cartasReacaoDoRules}from'../engine/reacaoRules';
import{criarCursor,avancarTurno,voltarTurno,logsDoTurnoAtual,resumoCursor,type ReplayCursor}from'../engine/replayPlayer';
import type{ReplayPayload,AcaoRegistrada}from'../engine/replayExport';
import type{IdJogador,IntencaoAcao,JogadorEstado,LogEntry}from'../types/game';
import{hexDistance,hexNeighbors,type Hex}from'../engine/hexGrid';
import{hexesEmAlcance}from'../engine/alcanceHex';
import{podeClicarHex,hexValidoParaMover}from'../engine/cliqueHex';
import{DockAtaque}from'./DockAtaque';
import{DockCondicoes}from'./DockCondicoes';
import{DockSkills}from'./DockSkills';
import{DockArtesMarciais}from'./DockArtesMarciais';
import{InventarioArmas}from'./InventarioArmas';
import{FilaMovimento}from'./FilaMovimento';
import rulesGlobal from '../../data/config/rules-global.json';
export type ModoJogo='1v1'|'cpu'|'replay';
export interface ReacaoPendente{gatilho:GatilhoReacao;dano_bruto:number;atacante_id:IdJogador}
export interface ArenaCombateTaticoProps{partida_inicial:PartidaTatica;seeds:Record<string,ShikigamiSeed>;deps:IntegradorDeps;modo_inicial?:ModoJogo;nivel_jogo?:number|string;replay_payload?:ReplayPayload;reacao_pendente?:ReacaoPendente|null;cartas_reacao_defensor?:CartaReacao[];onReacaoDecidida?:(c:CartaReacao|null)=>void;rng?:()=>number;titulo?:string}
const opDe=(id:IdJogador):IdJogador=>id==='p1'?'p2':'p1';
const nivelLutaNumero=(j:JogadorEstado):number=>{
 const escala=(rulesGlobal as any).nivel_luta?.escala ?? [];
 const idx=escala.indexOf(j.ficha.schema_slots['12_nivel_luta']);
 return Math.max(1,Math.min(5,idx>=0?idx+1:3));
};
const curvaNivel=(j:JogadorEstado):number=>Number((rulesGlobal as any).nivel_luta_curva?.niveis?.[String(nivelLutaNumero(j))]?.multiplicador_dano ?? 1);
const danoMedioBasico=(j:JogadorEstado):number=>j.stats_efetivos.atk_base*curvaNivel(j);
const danoMedioCarta=(j:JogadorEstado,carta:{efeito:Record<string,unknown>}):number=>j.stats_efetivos.atk_base*Number(carta.efeito.modificador_dano??1)*curvaNivel(j);
function casaEstrategica(origem:Hex,alvo:Hex,ocupadas:Set<string>,raio:number,nivel:number):Hex{
 const candidatos=hexNeighbors(origem).filter(h=>hexDistance({q:0,r:0},h)<=raio&&!ocupadas.has(`${h.q},${h.r}`));
 if(candidatos.length===0)return origem;
 const distanciaDesejada=nivel>=5?1:nivel>=3?2:3;
 return candidatos.sort((a,b)=>{
  const da=hexDistance(a,alvo),db=hexDistance(b,alvo);
  const ca=Math.abs(da-distanciaDesejada),cb=Math.abs(db-distanciaDesejada);
  const scoreA=nivel>=4?-da:ca;
  const scoreB=nivel>=4?-db:cb;
  return scoreA-scoreB;
 })[0]??origem;
}
function extrairD(logs:LogEntry[],lim=8):FeedbackDelta[]{const o:FeedbackDelta[]=[];for(let i=0;i<logs.length;i++){const l=logs[i];const p=l.payload??{};if(l.tipo==='dano'){const v=typeof p.dano_final==='number'?p.dano_final:0;if(v>0)o.push({id:`${l.turno}-${i}-d`,tipo:'pv_dano',valor:v})}else if(l.tipo==='cura'){const v=typeof p.cura==='number'?p.cura:typeof p.valor==='number'?p.valor:0;if(v>0)o.push({id:`${l.turno}-${i}-c`,tipo:'pv_cura',valor:v})}else if(l.tipo==='ea_gasto'){const v=typeof p.custo==='number'?p.custo:0;if(v>0)o.push({id:`${l.turno}-${i}-eg`,tipo:'ea_gasto',valor:v})}else if(l.tipo==='ea_ganho'){const v=typeof p.ganho==='number'?p.ganho:typeof p.valor==='number'?p.valor:0;if(v>0)o.push({id:`${l.turno}-${i}-ea`,tipo:'ea_ganho',valor:v})}}return o.slice(-lim)}
const nb=(j:JogadorEstado):NivelBarreira=>{const n=j.barreira?.nivel??0;return n===0||n===1||n===2||n===3||n===4?n:0};
const np=(p:PartidaTatica):PartidaTatica=>({...p,shikigami:p.shikigami??estadoShikigamiVazio(),condicao:p.condicao??estadoCondicaoVazio(),distancia:p.distancia??1});
export function ArenaCombateTatico({partida_inicial,seeds,deps,modo_inicial='1v1',nivel_jogo='2º Grau',replay_payload,reacao_pendente: reacao_pendente_prop = null,cartas_reacao_defensor=[],onReacaoDecidida,rng=Math.random,titulo='Arena Tática'}:ArenaCombateTaticoProps):React.ReactElement{
const[partida,setPartida]=useState<PartidaTatica>(()=>np(partida_inicial));
const[modo,setModo]=useState<ModoJogo>(modo_inicial);
const[mapaHex,setMapaHex]=useState(true);
const[acoes,setAcoes]=useState<AcaoRegistrada[]>([]);
const[agiu,setAgiu]=useState(false);
const[movimentos,setMovimentos]=useState(0);
const[botJogando,setBotJogando]=useState(false);
const[fimFechado,setFimFechado]=useState(false);
const[cursor,setCursor]=useState<ReplayCursor|null>(()=>replay_payload?criarCursor(replay_payload):null);
const[ultimo,setUltimo]=useState<{ok:boolean;motivo?:string}|null>(null);
const[reacao_pendente,setReacaoPendente]=useState<ReacaoPendente|null>(reacao_pendente_prop);
const[reacao_dano,setReacaoDano]=useState<{dano_bruto:number;dano_final:number}|null>(null);
const [zoomArena,setZoomArena]=useState(1);
const[mensagemPresenca,setMensagemPresenca]=useState('');
const [movimentando,setMovimentando]=useState(false);
const botDeps:BotExecDeps=useMemo(()=>({executar:(p,i,s,r)=>executarAcaoTatico(deps,p,i,s,r).resultado_acao}),[deps]);
const nivelBot=typeof nivel_jogo==='number'?nivel_jogo:['4º Grau','3º Grau','2º Grau','Semi-1º Grau','1º Grau','Especial','Especial Calamidade'].indexOf(nivel_jogo)+1;
const deltas=useMemo(()=>extrairD(partida.log_combate,8),[partida]);
const trocarTurno=()=>{setMovimentos(0);setAgiu(false);setPartida(p=>{const na=opDe(p.jogador_ativo);return{...p,jogador_ativo:na,oponente:opDe(na),turno_atual:p.turno_atual+1}})};
const consumirMovimento=()=>{const n=movimentos+1;setMovimentos(n);if(n>=3)setTimeout(trocarTurno,80)};
const exec=(i:IntencaoAcao)=>{if(partida.encerrada||movimentos>=3)return;if(modo==='cpu'&&partida.jogador_ativo==='p2')return;const r=executarTurnoTatico(deps,partida,i,seeds,rng);setAgiu(true);setAcoes(a=>[...a,{turno:partida.turno_atual,fase:partida.fase_atual,autor:partida.jogador_ativo,intencao:i,ok:!!(r.resultado_acao&&r.resultado_acao.ok),motivo:r.resultado_acao?.motivo}]);setPartida({...r.partida,log_combate:[...r.partida.log_combate,...r.logs]});setUltimo(r.resultado_acao?{ok:r.resultado_acao.ok,motivo:r.resultado_acao.motivo}:null);if(r.resultado_acao?.ok)consumirMovimento();const dl=r.logs.find(l=>l.tipo==='dano'&&(l as any).alvo===partida.oponente);if(dl){const p0=(dl.payload??{}) as any;const db=typeof p0.dano_bruto==='number'?p0.dano_bruto:0;const df=typeof p0.dano_final==='number'?p0.dano_final:0;const gat=i.tipo==='ataque_basico'?'ao_receber_ataque_corpo_a_corpo':(i.tipo==='arte_marcial'||i.tipo==='tecnica')?'ao_sofrer_tecnica_ea':null;if(gat&&db>0){const d0=partida.jogadores[partida.oponente];const cc:ContextoReacao={gatilho:gat as GatilhoReacao,dano_bruto:db,ea_defensor:d0.ea_atual,ea_mult_defensor:d0.custo_ea_mult};if(listarReacoesValidas(cartasDef,cc).some(x=>x.pode_usar)){setReacaoPendente({gatilho:gat as GatilhoReacao,dano_bruto:db,atacante_id:partida.jogador_ativo});setReacaoDano({dano_bruto:db,dano_final:df})}}}};
const ab=()=>exec({tipo:'ataque_basico',alvo_id:partida.oponente});
const pa=()=>exec({tipo:'passar'});
const uc=(cid:string)=>exec({tipo:'arte_marcial',alvo_id:partida.oponente,carta_id:cid});
const alvoShikigami=partida.shikigami?.tokens.find(t=>t.invocador===partida.oponente&&t.posicao_hex&&hexDistance(t.posicao_hex,partida.posicao_hex?.[partida.jogador_ativo]??{q:0,r:0})<=3);
const atirarPregoEmAlvo=(shikigamiId?:string)=>exec({tipo:'atirar_prego',alvo_id:partida.oponente,parametros:{com_ea:true,alcance:'casas',shikigami_id:shikigamiId}});
const usarSkill=(skillId:string)=>{if(skillId==='atirar-prego')exec({tipo:'atirar_prego',alvo_id:partida.oponente,parametros:{com_ea:true,alcance:'casas'}});else if(skillId==='grampo')exec({tipo:'grampo',alvo_id:partida.oponente});else if(skillId==='boneco-de-palha')exec({tipo:'boneco_de_palha',alvo_id:partida.oponente,parametros:{alcance:'curta'}});else exec({tipo:'tecnica',alvo_id:partida.oponente,carta_id:skillId})};
const skillDisponivel=(_skillId:string):boolean=>ativo.estado_foguinho==='ON';
const tecnicaDisponivel=(carta:{tipo:string;efeito:Record<string,unknown>}):boolean=>{
 const custo=Number(carta.efeito.custo_ea??0);
 return custo<=0 || ativo.estado_foguinho==='ON';
};
const excluirCarta=(cid:string)=>{setPartida(p=>{const j=p.jogadores[p.jogador_ativo];return{...p,jogadores:{...p.jogadores,[p.jogador_ativo]:{...j,cartas_mao:j.cartas_mao.filter(c=>c.id!==cid),pilha_descarte:[...j.pilha_descarte,j.cartas_mao.find(c=>c.id===cid)].filter((c):c is NonNullable<typeof c>=>Boolean(c))}}}})};
const prox=()=>{if(partida.encerrada)return;if(!agiu)return;const na=opDe(partida.jogador_ativo);setPartida({...partida,jogador_ativo:na,oponente:opDe(na),turno_atual:partida.turno_atual+1});setUltimo(null);setAgiu(false)};
const botJ=()=>{if(botJogando||partida.encerrada||partida.jogador_ativo!=='p2')return;setBotJogando(true);let atual=partida;for(let i=0;i<3&&!atual.encerrada;i++){
 const posAlvo=atual.posicao_hex?.p1??{q:-3,r:0};
 const posCpu=atual.posicao_hex?.p2??{q:3,r:0};
 const ocupadas=new Set<string>([`${posAlvo.q},${posAlvo.r}`,`${posCpu.q},${posCpu.r}`]);
 for(const t of atual.shikigami?.tokens??[])if(t.posicao_hex)ocupadas.add(`${t.posicao_hex.q},${t.posicao_hex.r}`);
 const novaCpu=casaEstrategica(posCpu,posAlvo,ocupadas,raioHex,nivelBot);
 ocupadas.delete(`${posCpu.q},${posCpu.r}`);
 ocupadas.add(`${novaCpu.q},${novaCpu.r}`);
 atual={...atual,posicao_hex:{...(atual.posicao_hex??{p1:posAlvo,p2:posCpu}),p2:novaCpu}};
 const tokens=(atual.shikigami?.tokens??[]).map(t=>{
  if(t.invocador!=='p2'||!t.posicao_hex)return t;
  const posToken=t.posicao_hex;
  ocupadas.delete(`${posToken.q},${posToken.r}`);
  const novaPos=casaEstrategica(posToken,posAlvo,ocupadas,raioHex,nivelBot);
  ocupadas.add(`${novaPos.q},${novaPos.r}`);
  return {...t,posicao_hex:novaPos};
 });
 if(atual.shikigami)atual={...atual,shikigami:{...atual.shikigami,tokens}};
 const r=executarTurnoBotComFallback(atual,'p2',seeds,botDeps,rng,nivelBot);atual=r.partida;
}setPartida(atual);setMovimentos(0);setAgiu(true);setTimeout(()=>{setBotJogando(false);trocarTurno()},120)};
const sw=(jid:IdJogador)=>{setPartida(p=>{const j=p.jogadores[jid];const r=toggleSwitch(j.ficha as unknown as Personagem,j.estado_foguinho);return{...p,jogadores:{...p.jogadores,[jid]:{...j,estado_foguinho:r.estado,stats_efetivos:r.stats_efetivos as unknown as JogadorEstado['stats_efetivos'],custo_ea_mult:r.custo_ea_mult}}}})};
const decidir=(c:CartaReacao|null)=>{onReacaoDecidida?.(c);const p=reacao_pendente;const dd=reacao_dano;setReacaoPendente(null);setReacaoDano(null);if(!c||!p)return;const idA=p.atacante_id;const idD=opDe(idA);const d0=partida.jogadores[idD];const ctx:ContextoReacao={gatilho:p.gatilho,dano_bruto:p.dano_bruto,ea_defensor:d0.ea_atual,ea_mult_defensor:d0.custo_ea_mult};const rr=aplicarReacao(c,ctx);setPartida(prev=>{const jd=prev.jogadores[idD];const ja=prev.jogadores[idA];const ratio=p.dano_bruto>0?rr.dano_bruto_apos/p.dano_bruto:1;const dev=dd?dd.dano_final*(1-ratio):0;const nvd={...jd,ea_atual:Math.max(0,jd.ea_atual-rr.custo_ea_gasto),pv_atual:Math.min(jd.pv_max,jd.pv_atual+dev)};const nva={...ja,pv_atual:Math.max(0,ja.pv_atual-rr.contra_dano)};const le:LogEntry={turno:prev.turno_atual,fase:prev.fase_atual,tipo:'status',mensagem:`Reação — ${rr.resumo}`,autor:idD};return{...prev,jogadores:{...prev.jogadores,[idD]:nvd,[idA]:nva},log_combate:[...prev.log_combate,le]}})};
const ativarC=(cid:string)=>{const cc=condCards.find(c=>c.id===cid);if(!cc)return;setPartida(prev=>{const r=ativarCondicao(prev.condicao??estadoCondicaoVazio(),cc,prev.jogador_ativo);if(!r.ok)return prev;const le:LogEntry={turno:prev.turno_atual,fase:prev.fase_atual,tipo:'status',mensagem:`Condição ativada: ${cc.nome}`,autor:prev.jogador_ativo};return{...prev,condicao:r.estado,log_combate:[...prev.log_combate,le]}})};
const rA=()=>{if(!cursor||!replay_payload)return;setCursor(avancarTurno(cursor,replay_payload))};
const rV=()=>{if(!cursor||!replay_payload)return;setCursor(voltarTurno(cursor,replay_payload))};
const defId:IdJogador=reacao_pendente?opDe(reacao_pendente.atacante_id):partida.jogador_ativo;
const cartasDef=useMemo(()=>cartas_reacao_defensor.length?cartas_reacao_defensor:cartasReacaoDoRules(),[cartas_reacao_defensor]);
const condCards=useMemo(()=>cartasCondicaoDoRules(),[]);
const condMods=useMemo(()=>modificadoresAgregados(partida.condicao??estadoCondicaoVazio()),[partida.condicao]);
const rcand=useMemo(()=>{if(!reacao_pendente)return[];const d=partida.jogadores[opDe(reacao_pendente.atacante_id)];const ctx:ContextoReacao={gatilho:reacao_pendente.gatilho,dano_bruto:reacao_pendente.dano_bruto,ea_defensor:d.ea_atual,ea_mult_defensor:d.custo_ea_mult};return listarReacoesValidas(cartasDef,ctx)},[reacao_pendente,cartasDef,partida]);
const abre=reacao_pendente!==null&&temReacaoAtivavel(rcand);
const box:React.CSSProperties={padding:10,borderRadius:6,background:'#1a1a1a',border:'1px solid #333'};
const act:React.CSSProperties={padding:'6px 12px',border:'1px solid #1e88e5',borderRadius:4,background:'#1e88e5',color:'#fff',cursor:'pointer',fontSize:12,fontWeight:'bold'};
const actD:React.CSSProperties={...act,border:'1px solid #555',background:'#333',cursor:'not-allowed',opacity:0.5};
const mbt=(m:ModoJogo,dis=false):React.CSSProperties=>({padding:'4px 12px',border:`1px solid ${modo===m?'#1e88e5':'#555'}`,borderRadius:4,background:modo===m?'#1e88e5':'transparent',color:'#fff',cursor:dis?'not-allowed':'pointer',fontSize:12,fontWeight:modo===m?'bold':'normal',opacity:dis?0.4:1});
const encerrada=partida.encerrada;const _totalMaos=(partida.jogadores.p1.cartas_mao.length+partida.jogadores.p2.cartas_mao.length);const raioHex=Math.max(3,Math.min(10,Math.ceil(_totalMaos/2)+2));const ativo=partida.jogadores[partida.jogador_ativo];const oponente=partida.jogadores[partida.oponente];
const vezCpu=modo==='cpu'&&partida.jogador_ativo==='p2';
const rangeVisao=(j:JogadorEstado):number=>j.estado_foguinho==='ON'?2+Math.ceil(j.ea_atual/j.ea_max*4):1;
const posP1=partida.posicao_hex?.p1??{q:-3,r:0};
const posP2=partida.posicao_hex?.p2??{q:3,r:0};
const p2Visivel=hexDistance(posP1,posP2)<=rangeVisao(partida.jogadores.p1);
const rangosVisao=[
 {hex:posP1,raio:rangeVisao(partida.jogadores.p1),cor:'#00a8ff'},
 {hex:posP2,raio:rangeVisao(partida.jogadores.p2),cor:'#00a8ff'},
];
const posicaoFeiticeiroP1=partida.shikigami?.tokens.some(t=>t.invocador==='p1'&&t.posicao_hex)?undefined:posP1;
const posicaoFeiticeiroP2=partida.shikigami?.tokens.some(t=>t.invocador==='p2'&&t.posicao_hex)?undefined:posP2;
const presencaAnterior=useRef<{p1:boolean;p2:boolean}|null>(null);
useEffect(()=>{
 const d=hexDistance(posP1,posP2);
 const p1Sentiu=d<=rangeVisao(partida.jogadores.p1);
 const p2Sentiu=d<=rangeVisao(partida.jogadores.p2);
 const anterior=presencaAnterior.current;
 if(anterior){
  if(p1Sentiu&&!anterior.p1)setMensagemPresenca(`${partida.jogadores.p1.ficha.name} sentiu a presença de ${partida.jogadores.p2.ficha.name}.`);
  else if(p2Sentiu&&!anterior.p2)setMensagemPresenca(`${partida.jogadores.p2.ficha.name} sentiu a presença de ${partida.jogadores.p1.ficha.name}.`);
 }
 presencaAnterior.current={p1:p1Sentiu,p2:p2Sentiu};
},[posP1.q,posP1.r,posP2.q,posP2.r,partida.jogadores.p1.estado_foguinho,partida.jogadores.p1.ea_atual,partida.jogadores.p2.estado_foguinho,partida.jogadores.p2.ea_atual]);
useEffect(()=>{if(modo==='cpu'&&vezCpu&&!partida.encerrada&&!botJogando)botJ()},[modo,vezCpu,partida.encerrada,botJogando]);
const casasAtuais=useMemo(()=>{
 const atual=partida.posicao_hex?.[partida.jogador_ativo]??(partida.jogador_ativo==='p1'?{q:-3,r:0}:{q:3,r:0});
 const ocupadas=new Set<string>();
 for(const id of ['p1','p2'] as IdJogador[]){
  const pos=partida.posicao_hex?.[id];
  if(pos)ocupadas.add(`${pos.q},${pos.r}`);
 }
 for(const t of partida.shikigami?.tokens??[])if(t.posicao_hex)ocupadas.add(`${t.posicao_hex.q},${t.posicao_hex.r}`);
 return hexNeighbors(atual).filter(h=>hexDistance({q:0,r:0},h)<=raioHex&&!ocupadas.has(`${h.q},${h.r}`));
},[partida.posicao_hex,partida.jogador_ativo,raioHex,partida.shikigami]);
const moverHex=(h:Hex)=>{if(!podeClicarHex(vezCpu,encerrada)||movimentos>=3)return;const atual=partida.posicao_hex?.[partida.jogador_ativo]??(partida.jogador_ativo==='p1'?{q:-3,r:0}:{q:3,r:0});if(!hexValidoParaMover(atual,h,raioHex))return;setPartida(p=>({...p,posicao_hex:{...(p.posicao_hex??{p1:{q:-3,r:0},p2:{q:3,r:0}}),[p.jogador_ativo]:h}}));setMovimentando(false);consumirMovimento()};
return(<ArenaLayout topo={<>{
    <><div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', ...box }}><strong style={{ fontSize: 14 }}>{titulo} · Nível {nivel_jogo}</strong><div style={{ display: 'flex', gap: 6 }}>
        <button type="button" style={mbt('1v1', true)} onClick={() => setModo('1v1')} disabled>1v1 desativado</button>
        <button type="button" style={mbt('cpu')} onClick={() => setModo('cpu')} disabled={encerrada}>Contra CPU</button>
        <button type="button" style={mbt('replay', !replay_payload)} onClick={() => { setModo('replay'); setCursor(replay_payload ? criarCursor(replay_payload) : null); } } disabled={!replay_payload}>Assistir Replay</button>
    </div></div><TopoArena nomeAlvo={oponente.ficha.name} armaAlvo={oponente.ferramenta_equipada?.nome ?? null} foco={!encerrada} timeP1={[{ nome: partida.jogadores.p1.ficha.name, segmentos: Math.min(4, Math.ceil(partida.jogadores.p1.pv_atual / Math.max(1, partida.jogadores.p1.pv_max) * 4)), vivo: partida.jogadores.p1.pv_atual > 0 }]} timeP2={[{ nome: partida.jogadores.p2.ficha.name, segmentos: Math.min(4, Math.ceil(partida.jogadores.p2.pv_atual / Math.max(1, partida.jogadores.p2.pv_max) * 4)), vivo: partida.jogadores.p2.pv_atual > 0 }]} /></>}</>} coluna={<>{<ColunaDireita logs={partida.log_combate} t1="T1" t2="T2" />}</>} centro={<>

{modo==='replay'&&replay_payload&&cursor&&(<div style={box}>
<div style={{display:'flex',gap:8,alignItems:'center',marginBottom:12}}>
<button type="button" onClick={rV} disabled={!resumoCursor(cursor).pode_voltar} style={resumoCursor(cursor).pode_voltar?act:actD}>← Voltar</button>
<span style={{fontSize:13,color:'#ffb300',fontWeight:'bold'}}>{resumoCursor(cursor).rotulo}</span>
<button type="button" onClick={rA} disabled={!resumoCursor(cursor).pode_avancar} style={resumoCursor(cursor).pode_avancar?act:actD}>Avançar →</button>
</div>
<div style={{fontSize:11,color:'#888',marginBottom:8}}>Replay: {replay_payload.meta.id_partida} · {replay_payload.meta.encerrada?`encerrada (venc: ${replay_payload.meta.vencedor??'?'})`:`turno final ${replay_payload.meta.turno_final}`}</div>
<div style={{maxHeight:320,overflowY:'auto',border:'1px solid #333',padding:8,borderRadius:4,background:'#111',fontSize:11}}>
{logsDoTurnoAtual(replay_payload,cursor).map((l,i)=><div key={`${l.turno}-${i}`} style={{marginBottom:4,color:l.tipo==='dano'?'#f44336':l.tipo==='cura'?'#4caf50':'#bbb'}}><span style={{color:'#666'}}>T{l.turno} [{l.fase}]</span> <span style={{color:'#888'}}>{l.tipo}</span> {l.mensagem}</div>)}
</div></div>)}
{modo!=='replay'&&(<>
<button type="button" style={act} onClick={()=>setMapaHex(v=>!v)}>{mapaHex?'Régua':'Hex'}</button>
{mapaHex?(<><ZoomControles zoom={zoomArena} onZoom={setZoomArena} />{mensagemPresenca&&<div style={{marginBottom:6,padding:'6px 8px',border:'1px solid #ffb300',borderRadius:4,color:'#ffb300',fontSize:11}}>⚠ {mensagemPresenca}</div>}<TabuleiroHex raio={raioHex} p1={partida.posicao_hex?.p1} p2={partida.posicao_hex?.p2} nomeP1={partida.jogadores.p1.ficha.name} nomeP2={partida.jogadores.p2.ficha.name} p1Visivel={true} p2Visivel={p2Visivel} zoom={zoomArena} shikigamis={partida.shikigami?.tokens??[]} feiticeiroP1={posicaoFeiticeiroP1} feiticeiroP2={posicaoFeiticeiroP2} rangosVisao={rangosVisao} alcance={2} destaque={hexesEmAlcance(partida.posicao_hex?.[partida.jogador_ativo] ?? {q:0,r:0}, 2).map((h)=>h.q+','+h.r)} onHex={moverHex}/></>):(<ReguaDistancia distancia={partida.distancia??1} disabled={encerrada} label_atacante={ativo.ficha.name} label_alvo={oponente.ficha.name} onAvancar={()=>setPartida(p=>({...p,distancia:avancar(p.distancia??1,1)}))} onRecuar={()=>setPartida(p=>({...p,distancia:recuar(p.distancia??1,1)}))}/>)}
<div style={{display:'flex',gap:12}}>{(['p1','p2']as IdJogador[]).map(jid=>{const j=partida.jogadores[jid];const nv=nb(j);const b=bordaBarreira(nv);const border=b==='none'?'1px solid #333':b;const ia=jid===partida.jogador_ativo;return(<div key={jid} style={{flex:1,...box,border,outline:ia?'2px solid #ffb300':'none',outlineOffset:-2}}>
<div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}><strong style={{fontSize:13}}>{j.ficha.name}</strong><span style={{fontSize:10,color:ia?'#ffb300':'#666'}}>{ia?'ATIVO':jid==='p2'&&modo==='cpu'?'CPU':''}</span></div>
<div style={{fontSize:11,color:'#bbb',marginBottom:3}}>Alma/PV {j.pv_atual.toFixed(0)}/{j.pv_max.toFixed(0)}<div style={{height:7,background:'#333',borderRadius:4,overflow:'hidden',marginTop:2}}><div style={{height:'100%',width:`${Math.max(0,Math.min(100,j.pv_atual/j.pv_max*100))}%`,background:'#d32f2f'}}/></div></div>
<div style={{fontSize:11,color:'#bbb',marginBottom:3}}>Energia Amaldiçoada {j.ea_atual.toFixed(0)}/{j.ea_max.toFixed(0)}<div style={{height:7,background:'#333',borderRadius:4,overflow:'hidden',marginTop:2}}><div style={{height:'100%',width:`${Math.max(0,Math.min(100,j.ea_atual/j.ea_max*100))}%`,background:'#4527a0'}}/></div></div>
<div style={{fontSize:10,color:'#f59e0b',marginTop:4}}>Ferramenta: {j.ferramenta_equipada?.nome ?? 'nenhuma'}</div>
<div style={{fontSize:10,color:'#888',marginTop:4}}>Energia Amaldiçoada: <span style={{color:j.estado_foguinho==='ON'?'#ffb300':'#666'}}>{j.estado_foguinho==='ON'?'LIGADA':'DESLIGADA'}</span><button type="button" onClick={()=>sw(jid)} disabled={encerrada||!ia} style={{marginLeft:6,fontSize:9,padding:'2px 6px',cursor:'pointer',background:j.estado_foguinho==='ON'?'#4527a0':'#333',color:'#fff',border:'1px solid #666',borderRadius:4}}>{j.estado_foguinho==='ON'?'Desligar':'Ligar'}</button></div>
</div>)})}</div>
<div style={{fontSize:10,color:'#888',marginBottom:4}}>Condições ativas: {(partida.condicao?.ativas??[]).map(a=>`${a.nome} (${a.duracao_restante})`).join(', ')||'—'} · mods: {JSON.stringify(condMods)}</div>
<FeedbackRecurso deltas={deltas} limite={8} nivel_barreira={nb(ativo)} titulo="Últimos deltas"/>
<div style={{maxHeight:120,overflowY:'auto',border:'1px solid #333',padding:6,borderRadius:4,background:'#111',fontSize:10}}>{partida.log_combate.slice(-12).map((l,i)=><div key={`${l.turno}-${i}`} style={{marginBottom:2}}><span style={{color:'#666'}}>T{l.turno} [{l.fase}]</span> <span style={{color:'#888'}}>{l.tipo}</span> {l.mensagem}</div>)}</div>
<div style={{display:'flex',gap:12}}>{(['p1','p2']as IdJogador[]).map(jid=>(<div key={`sh-${jid}`} style={{flex:1}}><PainelShikigami invocador={partida.jogadores[jid]} tokens={partida.shikigami?.tokens??[]} custo_ea_mult={partida.jogadores[jid].custo_ea_mult} disabled={encerrada||partida.jogador_ativo!==jid} onAtacar={t=>exec({tipo:'tecnica',alvo_id:partida.oponente,parametros:{shikigami_id:t.id,comando:'atacar'}})} onFarejar={t=>exec({tipo:'tecnica',alvo_id:partida.oponente,parametros:{shikigami_id:t.id,comando:'farejar'}})} onChoque={t=>exec({tipo:'tecnica',alvo_id:partida.oponente,parametros:{shikigami_id:t.id,comando:'choque'}})} onMorder={t=>exec({tipo:'tecnica',alvo_id:partida.oponente,parametros:{shikigami_id:t.id,comando:'morder'}})} onRecolher={()=>{}}/></div>))}</div>
{encerrada&&(<div style={{...box,textAlign:'center',fontSize:14,color:'#4caf50',fontWeight:'bold'}}>Partida encerrada. Vencedor: {partida.vencedor?partida.jogadores[partida.vencedor].ficha.name:'—'}</div>)}
{!encerrada&&(<div style={box}>
<div style={{fontSize:12,color:'#888',marginBottom:8}}>Ações — {ativo.ficha.name} (turno {partida.turno_atual})</div>
<InventarioArmas armas={[ativo.ferramenta_equipada?.nome].filter((x):x is string=>Boolean(x))} equipada={ativo.ferramenta_equipada?.nome ?? null} onEquipar={()=>{}} />
<DockArtesMarciais artes={ativo.cartas_mao.filter((x:any)=>x.tipo==="arte_marcial").map((x:any)=>({id:x.id,nome:x.nome,danoMedio:danoMedioCarta(ativo,x)}))} onUsar={(id)=>uc(id)} />
<DockAtaque variantes={[{id:"ataque_basico",nome:"Ataque básico",danoMedio:danoMedioBasico(ativo)}]} onUsar={()=>ab()} />
<DockSkills skills={ativo.ficha.skills.map(s=>({id:s.id,nome:s.nome,custoEa:0}))} onUsar={(id)=>usarSkill(id)} />
<CartaoFeiticeiro nome={ativo.ficha.name} pv={ativo.pv_atual} pvMax={ativo.pv_max} almaSegmentos={ativo.alma_segmentos} ea={ativo.ea_atual} eaMax={ativo.ea_max} eaOn={ativo.estado_foguinho==="ON"} />
<PainelAtributos atributos={(ativo as any).atributos_10 ?? {}} nucleo={(ativo as any).nucleo_switch_cor} />
<div style={{display:'flex',flexWrap:'wrap',gap:6,marginBottom:8}}>
<button type="button" style={act} onClick={ab} disabled={vezCpu||hexDistance(posP1,posP2)>1||ativo.estado_foguinho==='OFF'}>Ataque Corpo a Corpo · médio {danoMedioBasico(ativo).toFixed(1)}</button>
{alvoShikigami&&<button type="button" style={act} onClick={()=>atirarPregoEmAlvo(alvoShikigami.id)} disabled={vezCpu||movimentos>=3}>Atirar Prego — {alvoShikigami.nome}</button>}
<button type="button" style={act} onClick={pa} disabled={vezCpu}>Passar</button>
<button type="button" style={act} onClick={()=>exec({tipo:'ativar_pacto',alvo_id:partida.oponente})} disabled={vezCpu}>Ativar Pacto</button>
<button type="button" style={act} onClick={()=>exec({tipo:'usar_barreira'})} disabled={vezCpu||ativo.estado_foguinho==='OFF'}>Ativar Barreira</button>
<button type="button" style={act} onClick={()=>setMovimentando(v=>!v)} disabled={vezCpu||movimentos>=3}>Movimentar</button>
</div>
{movimentando&&(<div style={{...box,marginBottom:8}}>
<div style={{fontSize:11,color:'#888',marginBottom:6}}>Escolha uma casa adjacente disponível:</div>
<div style={{display:'flex',flexWrap:'wrap',gap:6}}>
{casasAtuais.map(h=>{const ocupada=hexDistance(h,posP1)===0||hexDistance(h,posP2)===0;return <button key={`${h.q},${h.r}`} type="button" onClick={()=>moverHex(h)} disabled={ocupada} style={ocupada?actD:act}>Casa ({h.q}, {h.r})</button>})}
</div>
</div>)}
{ultimo&&!ultimo.ok&&(<div style={{fontSize:11,color:'#f85149',marginBottom:6}}>⚠ {ultimo.motivo??'ação recusada'}</div>)}
<div style={{fontSize:11,color:'#888',marginBottom:4}}>Condições:</div>
<DockCondicoes itens={condCards.map(cc=>({id:cc.id,nome:cc.nome,turnos:cc.duracao_rodadas}))} onAtivar={(id)=>ativarC(id)} /><div style={{display:'flex',flexWrap:'wrap',gap:6,marginBottom:8}}>{condCards.map(c=><button key={c.id} type="button" style={act} onClick={()=>ativarC(c.id)}>{c.nome}</button>)}</div>
<div style={{fontSize:11,color:'#ffb300',marginBottom:8}}>Movimentos neste turno: {movimentos}/3</div>
<FilaMovimento total={3} usados={movimentos} />
<div style={{fontSize:11,color:'#888',marginBottom:4}}>Cartas e skills ({ativo.cartas_mao.length + ativo.ficha.skills.length}):</div>
<div style={{position:'fixed',right:12,top:80,width:360,maxHeight:'70vh',overflowY:'auto',zIndex:5,padding:10,border:'1px solid #00a8ff',borderRadius:8,background:'linear-gradient(145deg,#050507,#101014)',boxShadow:'0 0 18px rgba(0,168,255,.45)',display:'grid',gridTemplateColumns:'repeat(auto-fit,minmax(150px,1fr))',gap:8}}>
{(['ataque_basico','arte_marcial','esquiva','jujutsu','tecnica_inata','reversao','invocacao','dominio','ferramenta','condicao','reacao'] as const).map(tipo=>{
const cartas=ativo.cartas_mao.filter(c=>c.tipo===tipo);
const skills=tipo==='tecnica_inata'?ativo.ficha.skills:[];
if(cartas.length===0&&skills.length===0)return null;
return <details key={tipo} open style={{border:'1px solid #333',borderRadius:6,padding:8,background:'#111'}}><summary style={{cursor:'pointer',fontWeight:'bold',textTransform:'uppercase',fontSize:11}}>{tipo.replaceAll('_',' ')} ({cartas.length+skills.length})</summary><div style={{display:'grid',gap:6,marginTop:8}}>{cartas.map(c=><div key={c.id} style={{border:'1px solid #333',borderRadius:4,padding:6,background:'#181818'}}><button type="button" onClick={()=>uc(c.id)} disabled={vezCpu||movimentos>=3||!tecnicaDisponivel(c)} style={{...act,width:'100%',textAlign:'left',minHeight:54,display:'grid',gap:2,opacity:tecnicaDisponivel(c)?1:.45,cursor:tecnicaDisponivel(c)?'pointer':'not-allowed'}}><strong>{c.nome}</strong><span style={{fontSize:9,opacity:.8}}>{tecnicaDisponivel(c)?`Alvo: ${oponente.ficha.name} · médio ${danoMedioCarta(ativo,c).toFixed(1)} (sem mitigação)`:'Exige Energia Amaldiçoada ligada'}</span></button><button type="button" onClick={()=>excluirCarta(c.id)} disabled={vezCpu||movimentos>=3} style={{...actD,width:'100%',marginTop:4}}>Excluir carta</button></div>)}{skills.map(s=><button key={s.id} type="button" onClick={()=>usarSkill(s.id)} disabled={vezCpu||movimentos>=3||!skillDisponivel(s.id)} style={{...act,textAlign:'left',minHeight:54,display:'grid',gap:2,opacity:skillDisponivel(s.id)?1:.45,cursor:skillDisponivel(s.id)?'pointer':'not-allowed'}}><strong>{s.nome}</strong><span style={{fontSize:9,opacity:.8}}>{skillDisponivel(s.id)?`Alvo: ${oponente.ficha.name}`:'Exige Energia Amaldiçoada ligada'}</span></button>)}</div></details>;
})}
</div>
<div style={{marginTop:12,display:'flex',gap:6}}>
<button type="button" style={actD} disabled title="turno automatico">Próximo Turno →</button>
{modo==='cpu'&&partida.jogador_ativo==='p2'&&<button type="button" style={{...act,background:'#e65100',border:'1px solid #e65100'}} onClick={botJ}>CPU joga</button>}
</div></div>)}</>)}
<ModalReacao aberto={abre} gatilho={reacao_pendente?.gatilho??'ao_receber_ataque_corpo_a_corpo'} dano_bruto={reacao_pendente?.dano_bruto??0} cartas={rcand} ea_defensor={partida.jogadores[defId].ea_atual} onAtivar={c=>decidir(c)} onDeixarPassar={()=>decidir(null)}/>
<ModalFimPartida aberto={encerrada&&!fimFechado} partida={partida} acoes={acoes} config={{id_partida:partida.id_partida,ficha_p1:partida.jogadores.p1.ficha,ficha_p2:partida.jogadores.p2.ficha}} onReiniciar={()=>{setPartida(np(partida_inicial));setAcoes([]);setUltimo(null)}} onFechar={()=>setFimFechado(true)}/>
</>} dock={<></>} />)}

export default ArenaCombateTatico;
