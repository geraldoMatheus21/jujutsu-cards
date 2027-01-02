import{hexDistance,hexLoS,type Hex}from'./hexGrid';
export interface PercepcaoBot{olhos:Hex;raioVisao:number;raioEa:number;bloqueados:Set<string>}
export function visivelParaBot(p:PercepcaoBot,alvo:Hex):boolean{if(hexDistance(p.olhos,alvo)<=p.raioVisao&&hexLoS(p.olhos,alvo,p.bloqueados))return true;return hexDistance(p.olhos,alvo)<=p.raioEa}
export function alvosVisiveis(p:PercepcaoBot,alvos:Array<{id:string;hex:Hex}>):string[]{return alvos.filter(a=>visivelParaBot(p,a.hex)).map(a=>a.id)}
