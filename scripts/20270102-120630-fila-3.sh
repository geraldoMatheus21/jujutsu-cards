cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/auditoria.ts <<'EOF'
import{getTodasFichas,validarTudo,validarAtributosDasFichas}from'../data/loader';
export function auditarTudo(){const b=validarTudo();const erros=[...b.erros,...validarAtributosDasFichas()];if(getTodasFichas().length<22)erros.push('fichas<22');return{ok:erros.length===0,erros}}
EOF
mkdir -p docs
cat >> docs/documentacao.md <<'EOF'

## T245 — Armas e novos feiticeiros
- ArmaCard: id, nome, alcance, raridade, bonus_dano, custo_reforco_ea, origem, exclusivo_de, dropavel
- proximidade: danoPorProximidade(danoBase, distancia, alcanceMax) — mais perto = mais dano
- seed: data/decks/armas-seed.json (8 armas) · pool esporadico: buildArmasEsporadicas
- 22 fichas com atributos_10 (incl. probabilidade_kokusen)
EOF
cat >> docs/teste-arena.md <<'EOF'

## Checklist manual (wireframe)
1. ArenaLayout: topo (alvo + 5x5) / centro (tabuleiro) / coluna (log + fila)
2. TopoArena: alvo com foco; placar 5x5 reflete alma
3. ColunaDireita: filtros P1/P2/HEX/SISTEMA
4. ZoomControles: + / - / reset
5. Docks: Ataque, Condicoes, FilaMovimento 3-3-3-5, CartaoFeiticeiro, Skills, Artes Marciais
6. PainelAtributos: 10 linhas + nucleo cor
EOF
mkdir -p tests
cat > tests/bot-replay.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { visivelParaBot } from '../src/engine/botPov';
import { heuristicaPersonagem } from '../src/engine/botHeuristicas';
import { gerarSnapshot } from '../src/engine/replaySnapshot';
describe('bot/replay', () => {
  it('visao', () => { expect(visivelParaBot({ olhos: { q: 0, r: 0 }, raioVisao: 2, raioEa: 0, bloqueados: new Set() }, { q: 1, r: 0 })).toBe(true); });
  it('heuristica', () => { expect(heuristicaPersonagem('Megumi', { distancia: 2, eaPct: 0.5 }).acao).toBe('invocar_shikigami'); });
  it('snapshot', () => { const s = gerarSnapshot({ turno_atual: 3, posicao_hex: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } }, jogadores: { p1: { pv_atual: 100, pv_max: 100, estado_foguinho: 'OFF' }, p2: { pv_atual: 50, pv_max: 100, estado_foguinho: 'ON' } } } as any); expect(s.turno).toBe(3); expect(s.alma.p1).toBe(4); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "auditoria + docs + test bot/replay (T243, T245)" || echo nada
git pull --rebase --autostash origin main || true
git push