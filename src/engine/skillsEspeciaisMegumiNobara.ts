import type{TipoAcao}from'../types/game';
import type{SpecSkill}from'./skillsEspeciaisGojo';
export interface SpecSkillMegumiNobara extends SpecSkill{aplica_barreira_nivel?:1|2|3|4;handler_acao?:TipoAcao}
export const SKILLS_MEGUMI:Record<string,SpecSkillMegumiNobara>={
  'cortina-de-ocultacao':{id:'cortina-de-ocultacao',nome:'Cortina de Ocultação',aplica_barreira_nivel:2},
};
export const SKILLS_NOBARA:Record<string,SpecSkillMegumiNobara>={
  'atirar-prego':{id:'atirar-prego',nome:'Atirar Prego',handler_acao:'atirar_prego'},
  grampo:{id:'grampo',nome:'Grampo',handler_acao:'grampo'},
  'boneco-de-palha':{id:'boneco-de-palha',nome:'Boneco de Palha',handler_acao:'boneco_de_palha'},
};
export const specMegumi=(id:string):SpecSkillMegumiNobara|null=>SKILLS_MEGUMI[id]??null;
export const specNobara=(id:string):SpecSkillMegumiNobara|null=>SKILLS_NOBARA[id]??null;
export const specMegumiNobara=(id:string):SpecSkillMegumiNobara|null=>SKILLS_MEGUMI[id]??SKILLS_NOBARA[id]??null;
export const ehSkillMegumi=(id:string):boolean=>Object.prototype.hasOwnProperty.call(SKILLS_MEGUMI,id);
export const ehSkillNobara=(id:string):boolean=>Object.prototype.hasOwnProperty.call(SKILLS_NOBARA,id);
export const idsSkillsMegumi=():string[]=>Object.keys(SKILLS_MEGUMI).sort();
export const idsSkillsNobara=():string[]=>Object.keys(SKILLS_NOBARA).sort();
