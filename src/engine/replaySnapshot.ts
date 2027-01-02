import type{PartidaEstado}from'../types/game';
import{segmentosAlma}from'../types/game';
export interface SnapshotReplay{turno:number;posicoes:{p1:{q:number;r:number};p2:{q:number;r:number}};alma:{p1:number;p2:number};switchEa:{p1:string;p2:string};pontos_movimento:number}
export function gerarSnapshot(p:PartidaEstado):SnapshotReplay{const a=p.jogadores.p1,b=p.jogadores.p2;return{turno:p.turno_atual,posicoes:p.posicao_hex??{p1:{q:-3,r:0},p2:{q:3,r:0}},alma:{p1:segmentosAlma(a.pv_atual,a.pv_max),p2:segmentosAlma(b.pv_atual,b.pv_max)},switchEa:{p1:a.estado_foguinho,p2:b.estado_foguinho},pontos_movimento:p.pontos_movimento??0}}
