#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/replayExport.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{IdJogador,IntencaoAcao,LogEntry,PartidaConfig}from'../types/game';
import type{PartidaTatica}from'./integradorTatico';
export const REPLAY_VERSION='1.0.0';
export interface ReplayMeta{versao:string;timestamp:string;id_partida:string;turno_final:number;vencedor:IdJogador|null;encerrada:boolean;duracao_logs:number}
export interface AcaoRegistrada{turno:number;fase:string;autor:IdJogador;intencao:IntencaoAcao;ok:boolean;motivo?:string}
export interface ReplayPayload{meta:ReplayMeta;config:PartidaConfig;partida_final:PartidaTatica;logs:LogEntry[];acoes:AcaoRegistrada[]}
export interface ExportarReplayOpts{timestamp?:string;acoes?:AcaoRegistrada[]}
export interface ValidacaoReplay{ok:boolean;erros:string[]}
export function exportarReplay(p:PartidaTatica,c:PartidaConfig,o:ExportarReplayOpts={}):ReplayPayload{return{meta:{versao:REPLAY_VERSION,timestamp:o.timestamp??new Date().toISOString(),id_partida:p.id_partida,turno_final:p.turno_atual,vencedor:p.vencedor,encerrada:p.encerrada,duracao_logs:p.log_combate.length},config:c,partida_final:p,logs:p.log_combate,acoes:o.acoes??[]}}
function ord(v:unknown):unknown{if(v===null||typeof v!=='object')return v;if(Array.isArray(v))return v.map(ord);const o=v as Record<string,unknown>;const k=Object.keys(o).sort();const r:Record<string,unknown>={};for(const kk of k)r[kk]=ord(o[kk]);return r}
export function serializarReplay(p:ReplayPayload,pretty=true):string{const o=ord(p);return pretty?JSON.stringify(o,null,2):JSON.stringify(o)}
export function validarReplay(obj:unknown):ValidacaoReplay{const e:string[]=[];if(!obj||typeof obj!=='object')return{ok:false,erros:['payload não é objeto']};const p=obj as Record<string,unknown>;if(!p.meta||typeof p.meta!=='object')e.push('sem "meta"');else{const m=p.meta as Record<string,unknown>;if(typeof m.versao!=='string')e.push('meta.versao ausente');if(typeof m.timestamp!=='string')e.push('meta.timestamp ausente');if(typeof m.id_partida!=='string')e.push('meta.id_partida ausente');if(typeof m.turno_final!=='number')e.push('meta.turno_final ausente')}if(!p.config||typeof p.config!=='object')e.push('sem "config"');if(!p.partida_final||typeof p.partida_final!=='object')e.push('sem "partida_final"');if(!Array.isArray(p.logs))e.push('"logs" não é array');if(!Array.isArray(p.acoes))e.push('"acoes" não é array');return{ok:e.length===0,erros:e}}
export function carregarReplay(json:string):ReplayPayload{let p:unknown;try{p=JSON.parse(json)}catch(e){throw new Error(`Replay inválido: JSON malformado (${e instanceof Error?e.message:String(e)})`)}const{ok,erros}=validarReplay(p);if(!ok)throw new Error(`Replay inválido: ${erros.join('; ')}`);return p as ReplayPayload}
export const filenameReplay=(p:ReplayPayload):string=>`replay-${p.meta.id_partida}-t${p.meta.turno_final}.json`;
export function baixarReplay(p:ReplayPayload,filename?:string):void{if(typeof document==='undefined'||typeof URL==='undefined')throw new Error('baixarReplay requer browser');const nome=filename??filenameReplay(p);const c=serializarReplay(p,true);const blob=new Blob([c],{type:'application/json'});const url=URL.createObjectURL(blob);const a=document.createElement('a');a.href=url;a.download=nome;document.body.appendChild(a);a.click();document.body.removeChild(a);URL.revokeObjectURL(url)}
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"