import type{SpecSkill}from'./skillsEspeciaisGojo';
export interface SpecSkillNanami extends SpecSkill{ignora_defesa_pct?:number;critico_garantido?:boolean;crit_mult?:number;bonus_dano_em_pacto?:{mult:number}}
export const SKILLS_NANAMI:Record<string,SpecSkillNanami>={
  'proporcao-7-3':{id:'proporcao-7-3',nome:'Proporção 7:3',ignora_defesa_pct:0.7,critico_garantido:true,crit_mult:1.5},
  'hora-extra':{id:'hora-extra',nome:'Hora Extra (Restrição)',bonus_dano_em_pacto:{mult:1.5}},
};
export const specNanami=(id:string):SpecSkillNanami|null=>SKILLS_NANAMI[id]??null;
export const ehSkillNanami=(id:string):boolean=>Object.prototype.hasOwnProperty.call(SKILLS_NANAMI,id);
export const idsSkillsNanami=():string[]=>Object.keys(SKILLS_NANAMI).sort();
