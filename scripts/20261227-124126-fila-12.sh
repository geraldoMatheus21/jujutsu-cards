#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/botIa.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{IdJogador,IntencaoAcao,JogadorEstado}from'../types/game';
import type{PartidaTatica}from'./integradorTatico';
import type{ShikigamiSeed}from'./shikigami';
export const SWITCH_LIMIAR_EA_PCT=0.4;
export const EA_MIN_SKILL_PCT=0.2;
const RB=1,RA=5,RVR=12,R73=1,RP=5,RG=12;
export interface BotDecisao{intencao:IntencaoAcao;aproximar_casas?:number;ligar_switch_agora?:boolean;motivo:string}
export type PersonagemBot='gojo'|'nanami'|'megumi'|'nobara'|'yuji'|'outro';
function det(j:JogadorEstado):PersonagemBot{const s=new Set(j.ficha.skills.map(x=>x.id));const v=j.ficha.schema_slots['8_vocacao']??[];if(v.includes('Mestre de Shikigami'))return'megumi';if(s.has('proporcao-7-3')||s.has('hora-extra'))return'nanami';if(s.has('atirar-prego')||s.has('grampo'))return'nobara';if(s.has('azul')||s.has('vazio-roxo'))return'gojo';const il=(j.ficha.id||'').toLowerCase();if(il.includes('gojo'))return'gojo';if(il.includes('nanami'))return'nanami';if(il.includes('megumi'))return'megumi';if(il.includes('nobara'))return'nobara';if(il.includes('yuji'))return'yuji';return s.size===0?'yuji':'outro'}
const eaP=(j:JogadorEstado)=>j.ea_max>0?j.ea_atual/j.ea_max:0;
const naMao=(j:JogadorEstado,id:string)=>j.cartas_mao.some(c=>c.id===id);
const opDe=(id:IdJogador):IdJogador=>id==='p1'?'p2':'p1';
const passar=(m:string,ap?:number):BotDecisao=>{const d:BotDecisao={intencao:{tipo:'passar'},motivo:m};if(ap&&ap>0)d.aproximar_casas=ap;return d};
const basico=(_b:JogadorEstado,oi:IdJogador,dist:number)=>{if(dist<=RB)return{intencao:{tipo:'ataque_basico',alvo_id:oi},motivo:`ataque_basico (dist=${dist})`}as BotDecisao;return passar(`fora-de-alcance (dist=${dist})`,1)};
function dMeg(p:PartidaTatica,b:JogadorEstado,oi:IdJogador,dist:number,seeds:Record<string,ShikigamiSeed>):BotDecisao{const ts=p.shikigami?.tokens??[];const ma=ts.filter(t=>t.invocador===b.id_jogador);if(ma.length>0)return basico(b,oi,dist);const ss=Object.values(seeds);if(!ss.length)return basico(b,oi,dist);const ord=[...ss].sort((a,c)=>a.custo_invocacao_ea-c.custo_invocacao_ea);for(const s of ord){const c=s.custo_invocacao_ea*b.custo_ea_mult;if(b.ea_atual>=c)return{intencao:{tipo:'tecnica',alvo_id:oi,parametros:{shikigami_id:s.id}},motivo:`invocar ${s.nome}`}}return basico(b,oi,dist)}
function dNob(b:JogadorEstado,oi:IdJogador,dist:number,ep:number):BotDecisao{const pr=b.pregos_cravados.length;const tg=naMao(b,'grampo');const tp=naMao(b,'atirar-prego');if(tg&&pr>=2&&ep>EA_MIN_SKILL_PCT&&dist<=RG)return{intencao:{tipo:'grampo',alvo_id:oi},motivo:`grampo (${pr} pregos)`};if(tp&&dist<=RP){const ce=ep>0.3;return{intencao:{tipo:'atirar_prego',alvo_id:oi,parametros:{com_ea:ce}},motivo:ce?'prego com EA':'prego sem EA'}}return basico(b,oi,dist)}
function dNan(b:JogadorEstado,oi:IdJogador,dist:number,ep:number):BotDecisao{if(!b.pacto_usado&&!b.pacto_ativo){const cat=b.ficha.schema_slots['2_categoria_taxonomica']??[];if(cat.some(c=>/restri|pacto/i.test(c)))return{intencao:{tipo:'ativar_pacto',alvo_id:oi},motivo:'ativar pacto'}}if(naMao(b,'proporcao-7-3')&&b.pacto_ativo&&dist<=R73&&ep>EA_MIN_SKILL_PCT)return{intencao:{tipo:'arte_marcial',alvo_id:oi,carta_id:'proporcao-7-3'},motivo:'7:3'};if(naMao(b,'hora-extra')&&b.pacto_ativo&&dist<=R73&&ep>EA_MIN_SKILL_PCT)return{intencao:{tipo:'arte_marcial',alvo_id:oi,carta_id:'hora-extra'},motivo:'hora extra'};return basico(b,oi,dist)}
function dGoj(b:JogadorEstado,oi:IdJogador,dist:number,ep:number):BotDecisao{if(naMao(b,'azul')&&dist<=RA&&ep>EA_MIN_SKILL_PCT){const td=dist>1?'puxar':'empurrar';return{intencao:{tipo:'arte_marcial',alvo_id:oi,carta_id:'azul',parametros:{deslocamento_tipo:td}},motivo:`azul (${td})`}}if(naMao(b,'vazio-roxo')&&dist<=RVR&&ep>0.5)return{intencao:{tipo:'arte_marcial',alvo_id:oi,carta_id:'vazio-roxo'},motivo:'vazio roxo'};return basico(b,oi,dist)}
export function decidirAcaoBot(p:PartidaTatica,id:IdJogador,seeds:Record<string,ShikigamiSeed>={}):BotDecisao{const b=p.jogadores[id];const oi=opDe(id);const dist=typeof p.distancia==='number'?p.distancia:1;const ep=eaP(b);const ps=b.estado_foguinho!=='on'&&ep>SWITCH_LIMIAR_EA_PCT;const pers=det(b);let dec:BotDecisao;switch(pers){case'megumi':dec=dMeg(p,b,oi,dist,seeds);break;case'nanami':dec=dNan(b,oi,dist,ep);break;case'nobara':dec=dNob(b,oi,dist,ep);break;case'gojo':dec=dGoj(b,oi,dist,ep);break;default:dec=basico(b,oi,dist)}if(ps)dec={...dec,ligar_switch_agora:true};return dec}
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"