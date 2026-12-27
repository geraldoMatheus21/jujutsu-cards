#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/src/engine/tests/tatico.test.ts";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
import{describe,it,expect}from'vitest';
import{emAlcance,avancar,recuar,empurrar,puxar,deslocar,faixaDoAlcance,distanciaValida,distanciaEntre,ARENA_MIN,ARENA_MAX}from'../posicionamento';
import{estadoShikigamiVazio,invocar,manutencaoTurno,atacarComToken,recolher,destruirForcado,decrementarTravas,type ShikigamiSeed,type ShikigamiEstado}from'../shikigami';
import{normalizarCartaReacao,podeUsar,listarReacoesValidas,reacoesAtivaveis,aplicarReacao,aplicarPrimeiraValida,type CartaReacao,type ContextoReacao}from'../reacao';
import type{JogadorEstado}from'../../types/game';
function mJ(o:Partial<JogadorEstado>={}):JogadorEstado{return{id_jogador:'p1',ficha:{id:'megumi-t',name:'M',schema_slots:{'1_grau':'2º Grau'as any,'2_categoria_taxonomica':['feiticeiro'],'3_pv_base':30,'4_ea_base':15,'5_def_base':3,'6_atk_base':4,'7_manipulacao_ea':'media','8_vocacao':['Mestre de Shikigami'],'9_inventario':{weapon_slots:1,equipped_weapon:null,deck_capacity:'media',pending_tasks:[]},'10_removido':null,'11_estado_ea_switch':{ui_control:'toggle',default_state:'off'as any,targets:[]},'12_nivel_luta':'2º Grau'},nivel_barreira:2,skills:[],pacto_vinculativo_usado:false,pacto_vinculativo_ativo:false},pv_atual:30,pv_max:30,ea_atual:15,ea_max:15,estado_foguinho:'on'as any,stats_efetivos:{pv_base:30,ea_base:15,def_base:3,atk_base:4},mugen_ativo:false,custo_ea_mult:1,pregos_cravados:[],status_torcer:null,barreira:null,status_ativos:[],cartas_mao:[],pilha_compra:[],pilha_descarte:[],pacto_usado:false,pacto_ativo:false,pacto_permanente:false,...o}}
const S:ShikigamiSeed={id:'sh-sapo',nome:'Sapo',subtipo:'dez_sombras',descricao:'S',pv_token:18,def_token:3,dano_base:3,custo_invocacao_ea:2,custo_manutencao_ea_turno:1,penalidade_destruicao:{tipo:'perda_ea',perda_ea:5,trava_turnos:0}};
const SO:ShikigamiSeed={id:'sh-orochi',nome:'Orochi',subtipo:'dez_sombras',descricao:'O',pv_token:30,def_token:4,dano_base:8,custo_invocacao_ea:5,custo_manutencao_ea_turno:2,penalidade_destruicao:{tipo:'perda_ea_trava',perda_ea:10,trava_turnos:2}};
const SD:Record<string,ShikigamiSeed>={[S.id]:S,[SO.id]:SO};
const CE:CartaReacao={id:'e1',nome:'Esq',gatilhos:['ao_receber_ataque_corpo_a_corpo'],custo_ea:3,efeito:'esquiva'};
const CR:CartaReacao={id:'r1',nome:'Red',gatilhos:['ao_sofrer_tecnica_ea'],custo_ea:2,efeito:'reducao',reducao_pct:0.5,reducao_fixa:1};
const CC:CartaReacao={id:'c1',nome:'CG',gatilhos:['ao_receber_ataque_corpo_a_corpo'],custo_ea:4,efeito:'contra-golpe',contra_dano:5,deixa_passar_dano:true};
describe('posicionamento',()=>{
it('emAlcance faixas',()=>{expect(emAlcance('corpo-a-corpo',1)).toBe(true);expect(emAlcance('corpo-a-corpo',2)).toBe(false);expect(emAlcance('curta',2)).toBe(true);expect(emAlcance('media',4)).toBe(true);expect(emAlcance('longa',12)).toBe(true);expect(emAlcance('casas',3,3)).toBe(true);expect(emAlcance('casas',4,3)).toBe(false);expect(()=>emAlcance('x',1)).toThrow()});
it('deslocamentos',()=>{expect(avancar(5,3)).toBe(2);expect(avancar(2,5)).toBe(0);expect(recuar(5,3)).toBe(8);expect(recuar(10,5)).toBe(12);expect(empurrar(5,3)).toBe(8);expect(puxar(5,3)).toBe(2);expect(deslocar(0,-5)).toBe(ARENA_MIN);expect(deslocar(12,5)).toBe(ARENA_MAX)});
it('helpers',()=>{expect(faixaDoAlcance('corpo-a-corpo')).toEqual([0,1]);expect(faixaDoAlcance('casas')).toBeNull();expect(distanciaValida(0)).toBe(true);expect(distanciaValida(NaN)).toBe(false);expect(distanciaEntre(2,8)).toBe(6)})});
describe('shikigami',()=>{
it('invocar ok',()=>{const r=invocar(mJ(),estadoShikigamiVazio(),S);expect(r.ok).toBe(true);expect(r.ea_invocador_depois).toBe(13);expect(r.estado.tokens).toHaveLength(1)});
it('invocar rejeita',()=>{const j=mJ();j.ficha.schema_slots['8_vocacao']=['x'];expect(invocar(j,estadoShikigamiVazio(),S).motivo).toBe('vocacao_sem_mestre_de_shikigami');expect(invocar(mJ({estado_foguinho:'off'as any}),estadoShikigamiVazio(),S).motivo).toBe('switch_desligado');expect(invocar(mJ({ea_atual:1}),estadoShikigamiVazio(),S).motivo).toMatch(/ea_insuficiente/)});
it('manutencao',()=>{const est=invocar(mJ(),estadoShikigamiVazio(),S).estado;const r=manutencaoTurno(mJ(),est,SD);expect(r.ea_gasto).toBe(1);expect(r.estado.tokens[0].turnos_em_campo).toBe(1)});
it('destruicao forcada',()=>{const est=invocar(mJ(),estadoShikigamiVazio(),SO).estado;const r=destruirForcado(est,'sh-orochi',SD);expect(r.perda_ea).toBe(10);expect(r.trava_turnos).toBe(2);expect(r.estado.travas['sh-orochi']).toBe(2)});
it('atacar/recolher',()=>{const est=invocar(mJ(),estadoShikigamiVazio(),S).estado;expect(atacarComToken(est,'sh-sapo').dano_bruto).toBe(3);expect(recolher(est,'sh-sapo').estado.tokens).toHaveLength(0)});
it('decrementarTravas',()=>{const e:ShikigamiEstado={tokens:[],travas:{'sh-orochi':2,'sh-sapo':1}};const r1=decrementarTravas(e);expect(r1.travas['sh-orochi']).toBe(1);expect(r1.travas['sh-sapo']).toBeUndefined();const r2=decrementarTravas(r1);expect(r2.travas['sh-orochi']).toBeUndefined()})});
describe('reacao',()=>{
const ctx:ContextoReacao={gatilho:'ao_receber_ataque_corpo_a_corpo',dano_bruto:10,ea_defensor:5,ea_mult_defensor:1};
it('normalizar',()=>{expect(normalizarCartaReacao({id:'x',nome:'X',gatilhos:['ao_receber_ataque_corpo_a_corpo'],custo_ea:3,efeito:'esquiva'})).not.toBeNull();expect(normalizarCartaReacao({nome:'X',gatilhos:['ao_receber_ataque_corpo_a_corpo'],efeito:'esquiva'})).toBeNull();expect(normalizarCartaReacao({id:'x',gatilhos:['bogus'],efeito:'esquiva'})).toBeNull()});
it('podeUsar',()=>{expect(podeUsar(CE,ctx).ok).toBe(true);expect(podeUsar(CR,ctx).motivo).toBe('gatilho_nao_compativel');expect(podeUsar(CE,{...ctx,ea_defensor:1}).motivo).toMatch(/ea_insuficiente/)});
it('listar/ativaveis',()=>{expect(listarReacoesValidas([CE,CR,CC],ctx)).toHaveLength(3);expect(reacoesAtivaveis([CE,CR],ctx)).toHaveLength(1)});
it('aplicar',()=>{const r=aplicarReacao(CE,ctx);expect(r.dano_bruto_apos).toBe(0);expect(r.custo_ea_gasto).toBe(3);const r2=aplicarReacao(CR,{...ctx,gatilho:'ao_sofrer_tecnica_ea'});expect(r2.dano_bruto_apos).toBe(4);const r3=aplicarReacao(CC,ctx);expect(r3.contra_dano).toBe(5)});
it('primeiraValida',()=>{expect(aplicarPrimeiraValida([CR],{...ctx,gatilho:'ao_quebrar_barreira'})).toBeNull();const r=aplicarPrimeiraValida([CR,CE],ctx);expect(r?.carta.id).toBe('e1')})});
E
if [ -e "$F" ]; then cmp -s "$T" "$F" && { echo "SKIP: $F"; exit 0; }; echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1; fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"