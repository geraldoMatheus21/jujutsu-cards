#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/tests/tatico-b.test.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import{describe,it,expect}from'vitest';
import{SKILLS_GOJO,specGojo,idsSkillsGojo}from'../skillsEspeciaisGojo';
import{SKILLS_NANAMI,specNanami}from'../skillsEspeciaisNanami';
import{SKILLS_MEGUMI,SKILLS_NOBARA,specMegumi,specNobara}from'../skillsEspeciaisMegumiNobara';
import{specSkill,dispatcherInfo,personagemDeSkill,ehSkillEspecial,idsSkillsEspeciais}from'../skillsEspeciais';
import{estadoCondicaoVazio,ativar,aplicarInicioTurno,aplicarFimTurno,modificadoresAgregados,normalizarCartaCondicao,type CartaCondicao,type ContextoCondicao}from'../condicao';
import{decidirAcaoBot,SWITCH_LIMIAR_EA_PCT}from'../botIa';
import{executarTurnoBotComFallback,falhaRecuperavel,proximaTentativaFallback,MAX_TENTATIVAS,type BotExecDeps}from'../botIaFallbacks';
import type{PartidaEstado,JogadorEstado,ResultadoAcao,LogEntry}from'../../types/game';
import type{PartidaTatica}from'../integradorTatico';
import type{ShikigamiSeed}from'../shikigami';
function mJ(o:Partial<JogadorEstado>={}):JogadorEstado{return{id_jogador:'p1',ficha:{id:'yuji-t',name:'Y',schema_slots:{'1_grau':'1º Grau'as any,'2_categoria_taxonomica':['feiticeiro'],'3_pv_base':30,'4_ea_base':15,'5_def_base':3,'6_atk_base':5,'7_manipulacao_ea':'media','8_vocacao':['Artes Marciais'],'9_inventario':{weapon_slots:1,equipped_weapon:null,deck_capacity:'media',pending_tasks:[]},'10_removido':null,'11_estado_ea_switch':{ui_control:'toggle',default_state:'off'as any,targets:[]},'12_nivel_luta':'1º Grau'},nivel_barreira:2,skills:[],pacto_vinculativo_usado:false,pacto_vinculativo_ativo:false},pv_atual:30,pv_max:30,ea_atual:15,ea_max:15,estado_foguinho:'off'as any,stats_efetivos:{pv_base:30,ea_base:15,def_base:3,atk_base:5},mugen_ativo:false,custo_ea_mult:1,pregos_cravados:[],status_torcer:null,barreira:null,status_ativos:[],cartas_mao:[],pilha_compra:[],pilha_descarte:[],pacto_usado:false,pacto_ativo:false,pacto_permanente:false,...o}}
function mP(o1:Partial<JogadorEstado>={},o2:Partial<JogadorEstado>={},d=1):PartidaTatica{return{id_partida:'t1',turno_atual:1,fase_atual:'acao',jogador_ativo:'p1',oponente:'p2',jogadores:{p1:mJ({id_jogador:'p1',...o1}),p2:mJ({id_jogador:'p2',...o2})},status_globais:[],log_combate:[],vencedor:null,encerrada:false,distancia:d}as PartidaTatica}
const S:ShikigamiSeed={id:'sh-sapo',nome:'Sapo',subtipo:'dez_sombras',descricao:'S',pv_token:18,def_token:3,dano_base:3,custo_invocacao_ea:2,custo_manutencao_ea_turno:1,penalidade_destruicao:{tipo:'perda_ea',perda_ea:5,trava_turnos:0}};
const SD:Record<string,ShikigamiSeed>={[S.id]:S};
const CTX:ContextoCondicao={partida_encerrada:false,pv_jogadores:{p1:10,p2:10},ea_jogadores:{p1:10,p2:10},tem_barreira:{p1:false,p2:false}};
describe('skillsEspeciais',()=>{
it('Gojo 6 skills',()=>{expect(idsSkillsGojo()).toHaveLength(6);expect(specGojo('azul')?.deslocamento).toEqual({tipo:'empurrar',casas:6});expect(specGojo('vazio-roxo')?.deslocamento?.casas).toBe(10);expect(specGojo('azul-super-avanco')?.ignora_mitigacao_total).toBe(true);expect(specGojo('vermelho')?.bonus_taxonomia?.mult).toBe(1.5)});
it('Nanami 2 skills',()=>{expect(Object.keys(SKILLS_NANAMI)).toHaveLength(2);expect(specNanami('proporcao-7-3')?.ignora_defesa_pct).toBe(0.7);expect(specNanami('hora-extra')?.bonus_dano_em_pacto?.mult).toBe(1.5)});
it('Megumi/Nobara',()=>{expect(Object.keys(SKILLS_MEGUMI)).toHaveLength(1);expect(Object.keys(SKILLS_NOBARA)).toHaveLength(3);expect(specMegumi('cortina-de-ocultacao')?.aplica_barreira_nivel).toBe(2);expect(specNobara('grampo')?.handler_acao).toBe('grampo')});
it('dispatcher',()=>{expect(personagemDeSkill('azul')).toBe('gojo');expect(personagemDeSkill('proporcao-7-3')).toBe('nanami');expect(personagemDeSkill('cortina-de-ocultacao')).toBe('megumi');expect(personagemDeSkill('grampo')).toBe('nobara');expect(dispatcherInfo('grampo')?.tipo).toBe('handler');expect(dispatcherInfo('cortina-de-ocultacao')?.tipo).toBe('barreira');expect(dispatcherInfo('azul')?.tipo).toBe('efeito');expect(specSkill('nao')).toBeNull();expect(ehSkillEspecial('azul')).toBe(true);expect(idsSkillsEspeciais().length).toBeGreaterThan(0)})});
describe('condicao',()=>{
const c1:CartaCondicao={id:'a',nome:'A',duracao_rodadas:3,modificadores_globais:{dano_bonus:2}};
it('ativar+expiracao',()=>{const s1=ativar(estadoCondicaoVazio(),c1,'p1').estado;expect(s1.ativas).toHaveLength(1);expect(ativar(s1,c1,'p1').motivo).toBe('ja_ativa');const f1=aplicarFimTurno(s1);expect(f1.estado.ativas[0].duracao_restante).toBe(2);const f3=aplicarFimTurno(aplicarFimTurno(f1.estado).estado);expect(f3.estado.ativas).toHaveLength(0);expect(f3.expiradas).toHaveLength(1)});
it('indefinida',()=>{const c={...c1,duracao_rodadas:0};const s1=ativar(estadoCondicaoVazio(),c,'p1').estado;expect(aplicarFimTurno(s1).estado.ativas).toHaveLength(1)});
it('quebra pv_alvo',()=>{const c={...c1,condicao_quebra:{tipo:'pv_alvo_zerado'as const,alvo_id:'p2'as const}};const s1=ativar(estadoCondicaoVazio(),c,'p1').estado;const r=aplicarInicioTurno(s1,{...CTX,pv_jogadores:{p1:10,p2:0}});expect(r.removidas).toHaveLength(1)});
it('modAgregados',()=>{const a:CartaCondicao={id:'x',nome:'X',duracao_rodadas:3,modificadores_globais:{d:2}};const b:CartaCondicao={id:'y',nome:'Y',duracao_rodadas:3,modificadores_globais:{d:3,f:1}};let s=estadoCondicaoVazio();s=ativar(s,a,'p1').estado;s=ativar(s,b,'p1').estado;expect(modificadoresAgregados(s)).toEqual({d:5,f:1})});
it('normalizar',()=>{const c=normalizarCartaCondicao({id:'x',nome:'X',duracao_rodadas:2,modificadores_globais:{f:true,n:4}});expect(c?.modificadores_globais).toEqual({f:1,n:4});expect(normalizarCartaCondicao({nome:'X',duracao_rodadas:1})).toBeNull()})});
describe('botIa',()=>{
it('Yuji basico/aproximar',()=>{expect(decidirAcaoBot(mP({}, {},1),'p1',SD).intencao.tipo).toBe('ataque_basico');const d=decidirAcaoBot(mP({}, {},5),'p1',SD);expect(d.intencao.tipo).toBe('passar');expect(d.aproximar_casas).toBe(1)});
it('switch flag',()=>{expect(decidirAcaoBot(mP({ea_atual:15,ea_max:15,estado_foguinho:'off'as any}),'p1',SD).ligar_switch_agora).toBe(true);expect(decidirAcaoBot(mP({ea_atual:5,ea_max:15,estado_foguinho:'off'as any}),'p1',SD).ligar_switch_agora).toBeUndefined();expect(decidirAcaoBot(mP({ea_atual:15,ea_max:15,estado_foguinho:'on'as any}),'p1',SD).ligar_switch_agora).toBeUndefined()});
it('Megumi invoca',()=>{const f=mJ().ficha;f.schema_slots['8_vocacao']=['Mestre de Shikigami'];f.id='megumi-t';const d=decidirAcaoBot(mP({ficha:f}),'p1',SD);expect(d.intencao.tipo).toBe('tecnica');expect(d.intencao.parametros?.shikigami_id).toBe('sh-sapo')})});
describe('botIaFallbacks',()=>{
it('classificacao',()=>{expect(falhaRecuperavel({ok:true,partida:mP()as PartidaEstado,logs:[]})).toBe(false);expect(falhaRecuperavel({ok:false,motivo:'ea_insuficiente (x)',partida:mP()as PartidaEstado,logs:[]})).toBe(true);expect(falhaRecuperavel({ok:false,motivo:'partida_encerrada',partida:mP()as PartidaEstado,logs:[]})).toBe(false)});
it('proxima tentativa',()=>{expect(proximaTentativaFallback(mP({}, {},5),'p1','fora-de-alcance')?.aproximar_casas).toBe(1);expect(proximaTentativaFallback(mP({}, {},1),'p1','ea_insuficiente (x)')?.intencao.tipo).toBe('ataque_basico');expect(proximaTentativaFallback(mP({}, {},1),'p1','switch_desligado')?.aproximar_casas).toBeUndefined()});
it('executar com fallback',()=>{const p=mP({}, {},5);let calls=0;const deps:BotExecDeps={executar:()=>{calls++;return calls===1?{ok:false,motivo:'ea_insuficiente (x)',partida:p as PartidaEstado,logs:[]}:{ok:true,partida:p as PartidaEstado,logs:[]}}};const r=executarTurnoBotComFallback(p,'p1',SD,deps);expect(r.tentativas).toBe(2);expect(r.resultado.ok).toBe(true)});
it('max tentativas',()=>{const p=mP({}, {},5);const deps:BotExecDeps={executar:()=>({ok:false,motivo:'fora-de-alcance',partida:p as PartidaEstado,logs:[]})};const r=executarTurnoBotComFallback(p,'p1',SD,deps);expect(r.tentativas).toBe(MAX_TENTATIVAS)});
it('nao recuperavel sem retry',()=>{const p=mP({}, {},1);const deps:BotExecDeps={executar:()=>({ok:false,motivo:'partida_encerrada',partida:p as PartidaEstado,logs:[]})};const r=executarTurnoBotComFallback(p,'p1',SD,deps);expect(r.tentativas).toBe(1)})});
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"