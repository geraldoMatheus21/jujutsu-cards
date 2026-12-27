#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/botIaFallbacks.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{IdJogador,IntencaoAcao,ResultadoAcao}from'../types/game';
import type{PartidaTatica}from'./integradorTatico';
import type{ShikigamiSeed}from'./shikigami';
import{decidirAcaoBot,type BotDecisao}from'./botIa';
import{avancar}from'./posicionamento';
export const MAX_TENTATIVAS=3;
export const MOTIVOS_RECUPERAVEIS:readonly string[]=['ea_insuficiente','fora-de-alcance','carta_nao_esta_na_mao','token_ja_ativo','trava_ativa','switch_desligado','vocacao_sem_mestre_de_shikigami','tipo_nao_implementado','tecnica_nao_encontrada','tecnica_sem_casas_exatas'];
export interface BotExecDeps{executar:(p:PartidaTatica,i:IntencaoAcao,s:Record<string,ShikigamiSeed>,r:()=>number)=>ResultadoAcao}
export interface BotTurnoResultado{partida:PartidaTatica;decisao_final:BotDecisao;resultado:ResultadoAcao;tentativas:number;logs:ResultadoAcao['logs']}
export function falhaRecuperavel(res:ResultadoAcao):boolean{if(res.ok)return false;if(!res.motivo)return false;for(const p of MOTIVOS_RECUPERAVEIS)if(res.motivo.startsWith(p))return true;return false}
const opDe=(id:IdJogador):IdJogador=>id==='p1'?'p2':'p1';
export function proximaTentativaFallback(p:PartidaTatica,id:IdJogador,motivo:string):BotDecisao|null{const oi=opDe(id);const dist=typeof p.distancia==='number'?p.distancia:1;const ec=dist<=1;if(motivo.startsWith('fora-de-alcance'))return{intencao:{tipo:'passar'},aproximar_casas:1,motivo:'fallback: fora-de-alcance'};if(motivo.startsWith('switch_desligado'))return{intencao:{tipo:'passar'},motivo:'fallback: switch_desligado'};if(ec)return{intencao:{tipo:'ataque_basico',alvo_id:oi},motivo:`fallback (${motivo.split(' ')[0]})`};return{intencao:{tipo:'passar'},aproximar_casas:1,motivo:`fallback (${motivo.split(' ')[0]}) → aproximar`}}
function aplicarPre(p:PartidaTatica,id:IdJogador,d:BotDecisao):PartidaTatica{let pp=p;if(d.ligar_switch_agora){const b=pp.jogadores[id];if(b.estado_foguinho!=='on')pp={...pp,jogadores:{...pp.jogadores,[id]:{...b,estado_foguinho:'on'}}}}if(d.aproximar_casas&&d.aproximar_casas>0){const dist=typeof pp.distancia==='number'?pp.distancia:1;const nv=avancar(dist,d.aproximar_casas);if(nv!==dist)pp={...pp,distancia:nv}}return pp}
export function executarTurnoBotComFallback(p0:PartidaTatica,id:IdJogador,seeds:Record<string,ShikigamiSeed>,deps:BotExecDeps,rng:()=>number=Math.random):BotTurnoResultado{let p=p0;let d=decidirAcaoBot(p,id,seeds);let ult:ResultadoAcao={ok:false,motivo:'nao_executado',partida:p,logs:[]};const logs:ResultadoAcao['logs']=[];let t=0;while(t<MAX_TENTATIVAS){t++;const pre=aplicarPre(p,id,d);const res=deps.executar(pre,d.intencao,seeds,rng);ult=res;logs.push(...res.logs);p={...pre,...(res.partida as PartidaTatica)};if(res.ok)return{partida:p,decisao_final:d,resultado:res,tentativas:t,logs};if(!falhaRecuperavel(res))return{partida:p,decisao_final:d,resultado:res,tentativas:t,logs};const prox=proximaTentativaFallback(p,id,res.motivo??'');if(!prox)return{partida:p,decisao_final:d,resultado:res,tentativas:t,logs};d=prox}return{partida:p,decisao_final:d,resultado:ult,tentativas:t,logs}}
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"