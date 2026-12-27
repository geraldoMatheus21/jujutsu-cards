#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/skillsEspeciais.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import type{Deslocamento}from'../types/game';
import{SKILLS_GOJO,specGojo,ehSkillGojo,idsSkillsGojo,type SpecSkill,type BonusTaxonomia,type CuraSkill}from'./skillsEspeciaisGojo';
import{SKILLS_NANAMI,specNanami,ehSkillNanami,idsSkillsNanami,type SpecSkillNanami}from'./skillsEspeciaisNanami';
import{SKILLS_MEGUMI,SKILLS_NOBARA,specMegumi,specNobara,specMegumiNobara,ehSkillMegumi,ehSkillNobara,idsSkillsMegumi,idsSkillsNobara,type SpecSkillMegumiNobara}from'./skillsEspeciaisMegumiNobara';
export{SKILLS_GOJO,specGojo,ehSkillGojo,idsSkillsGojo,SKILLS_NANAMI,specNanami,ehSkillNanami,idsSkillsNanami,SKILLS_MEGUMI,SKILLS_NOBARA,specMegumi,specNobara,specMegumiNobara,ehSkillMegumi,ehSkillNobara,idsSkillsMegumi,idsSkillsNobara};
export type{SpecSkill,BonusTaxonomia,CuraSkill,SpecSkillNanami,SpecSkillMegumiNobara};
export interface SpecSkillUnificada{id:string;nome:string;deslocamento?:Deslocamento;ignora_mitigacao_total?:boolean;ignora_barreira?:boolean;bonus_taxonomia?:BonusTaxonomia;aplica_torcer?:boolean;cura?:CuraSkill;ignora_defesa_pct?:number;critico_garantido?:boolean;crit_mult?:number;bonus_dano_em_pacto?:{mult:number};aplica_barreira_nivel?:1|2|3|4;handler_acao?:string}
export type PersonagemSkill='gojo'|'nanami'|'megumi'|'nobara';
export type TipoExecucao='handler'|'barreira'|'efeito';
export interface DispatcherInfo{spec:SpecSkillUnificada;personagem:PersonagemSkill;tipo:TipoExecucao}
type E={spec:SpecSkillUnificada;personagem:PersonagemSkill};
function build():Record<string,E>{const o:Record<string,E>={};for(const[id,s]of Object.entries(SKILLS_GOJO))o[id]={spec:s as SpecSkillUnificada,personagem:'gojo'};for(const[id,s]of Object.entries(SKILLS_NANAMI))o[id]={spec:s as SpecSkillUnificada,personagem:'nanami'};for(const[id,s]of Object.entries(SKILLS_MEGUMI))o[id]={spec:s as SpecSkillUnificada,personagem:'megumi'};for(const[id,s]of Object.entries(SKILLS_NOBARA))o[id]={spec:s as SpecSkillUnificada,personagem:'nobara'};return o}
const REG=build();
export const specSkill=(id:string):SpecSkillUnificada|null=>{const e=REG[id];return e?{...e.spec}:null};
export const personagemDeSkill=(id:string):PersonagemSkill|null=>REG[id]?.personagem??null;
export const ehSkillEspecial=(id:string):boolean=>Object.prototype.hasOwnProperty.call(REG,id);
export const idsSkillsEspeciais=():string[]=>Object.keys(REG).sort();
export function idsPorPersonagem():Record<PersonagemSkill,string[]>{const o:Record<PersonagemSkill,string[]>={gojo:[],nanami:[],megumi:[],nobara:[]};for(const[id,e]of Object.entries(REG))o[e.personagem].push(id);for(const k of Object.keys(o)as PersonagemSkill[])o[k].sort();return o}
export function dispatcherInfo(id:string):DispatcherInfo|null{const e=REG[id];if(!e)return null;let t:TipoExecucao='efeito';if(e.spec.handler_acao)t='handler';else if(e.spec.aplica_barreira_nivel)t='barreira';return{spec:{...e.spec},personagem:e.personagem,tipo:t}}
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"