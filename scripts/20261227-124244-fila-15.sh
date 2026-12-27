#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/replayPlayer.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{LogEntry}from'../types/game';
import type{ReplayPayload}from'./replayExport';
export interface ReplayCursor{turno_atual:number;turno_max:number;turnos:number[];total_passos:number}
export interface ResumoCursor{turno_atual:number;passo:number;total_passos:number;pode_avancar:boolean;pode_voltar:boolean;rotulo:string}
export function turnosDisponiveis(p:ReplayPayload):number[]{const s=new Set<number>();for(const l of p.logs)if(typeof l.turno==='number'&&Number.isFinite(l.turno))s.add(l.turno);return Array.from(s).sort((a,b)=>a-b)}
export function criarCursor(p:ReplayPayload):ReplayCursor{const ts=turnosDisponiveis(p);const tm=ts.length>0?ts[ts.length-1]:0;return{turno_atual:0,turno_max:tm,turnos:ts,total_passos:ts.length}}
export const podeAvancar=(c:ReplayCursor):boolean=>c.turno_atual<c.turno_max;
export const podeVoltar=(c:ReplayCursor):boolean=>c.turno_atual>0;
export function avancarTurno(c:ReplayCursor,_p?:ReplayPayload):ReplayCursor{for(const t of c.turnos)if(t>c.turno_atual)return{...c,turno_atual:t};return c}
export function voltarTurno(c:ReplayCursor,_p?:ReplayPayload):ReplayCursor{if(c.turno_atual===0)return c;let ant=0;for(const t of c.turnos){if(t<c.turno_atual)ant=t;else break}return{...c,turno_atual:ant}}
export function irParaTurno(c:ReplayCursor,_p:ReplayPayload,t:number):ReplayCursor{if(t===0)return{...c,turno_atual:0};if(c.turnos.includes(t))return{...c,turno_atual:t};return c}
export const logsAteCursor=(p:ReplayPayload,c:ReplayCursor):LogEntry[]=>c.turno_atual===0?[]:p.logs.filter(l=>l.turno<=c.turno_atual);
export const logsDoTurnoAtual=(p:ReplayPayload,c:ReplayCursor):LogEntry[]=>c.turno_atual===0?[]:p.logs.filter(l=>l.turno===c.turno_atual);
export const logsDoTurno=(p:ReplayPayload,t:number):LogEntry[]=>p.logs.filter(l=>l.turno===t);
export function resumoCursor(c:ReplayCursor):ResumoCursor{let passo=0;for(let i=0;i<c.turnos.length;i++){if(c.turnos[i]===c.turno_atual){passo=i+1;break}}const av=podeAvancar(c);const vv=podeVoltar(c);const rot=c.turno_atual===0?'Antes do início':`Turno ${c.turno_atual} (${passo}/${c.total_passos})`;return{turno_atual:c.turno_atual,passo,total_passos:c.total_passos,pode_avancar:av,pode_voltar:vv,rotulo:rot}}
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"