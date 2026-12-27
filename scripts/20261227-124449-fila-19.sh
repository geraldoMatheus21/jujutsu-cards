#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)";F="$R/docs/consolidado-59.md";T="$(mktemp)";trap 'rm -f "$T"' EXIT
cat > "$T" <<'E'
# Jujutsu Cards — Consolidação 1–59 (task 59)

Documento-síntese do estado do projeto após as tasks 1–59. Cobre arquitetura, modelo de dados, motor de regras, sistemas táticos, UI, bot/replay e dívidas técnicas.

## 1. Visão geral

**Jujutsu Cards** é um card game de duelos 1v1 baseado em Jujutsu Kaisen, com 5 personagens (Yuji, Megumi, Nobara, Nanami, Gojo), motor determinístico (dados em JSON + engine em TypeScript) e arena React.

Fluxo: `data/*.json` → `src/data/loader.ts` → `src/types/game.ts` → `src/engine/*` → `src/components/*`.

## 2. Estado do catálogo

| Bloco | Tasks | Estado |
|---|---|---|
| Base do motor | 1–40 | ✅ |
| Fechamento MVP | 41–42 | ✅ |
| Fechamento MVP | 43 | ⏸️ pulada (docs base vazios) |
| Combate tático | 44–50a | ✅ |
| Combate tático | 50b | ⏳ pendente (patch em acao.ts) |
| Skills | 49a–d | ✅ |
| UI tática | 51–54 | ✅ |
| Modo solo/replay | 55a–57 | ✅ |
| Testes | 58a–b | ✅ |
| Doc final | 59 | ✅ este arquivo |

## 3. Arquitetura — módulos do motor (44–59)

- `posicionamento.ts` (44) — arena 0–12 casas, `emAlcance`, `avancar`/`recuar`/`empurrar`/`puxar`
- `shikigami.ts` (46) — ciclo de vida dos 4 tokens das Dez Sombras
- `reacao.ts` (47) — janela fora do turno (`esquiva`, `reducao`, `contra-golpe`)
- `condicao.ts` (48) — cartas de condição (ativação, quebra, expiração, modificadores)
- `skillsEspeciaisGojo.ts` (49a) — 6 skills (Azul, Super Avanço, Torcer, Reversão, Vermelho, Vazio Roxo)
- `skillsEspeciaisNanami.ts` (49b) — 2 skills (7:3, Hora Extra)
- `skillsEspeciaisMegumiNobara.ts` (49c) — Cortina (Megumi) + 3 handlers (Nobara)
- `skillsEspeciais.ts` (49d) — registry unificado + `dispatcherInfo`
- `integradorTatico.ts` (50a) — fase 1/3/4 táticas sobre `PartidaEstado` → `PartidaTatica`
- `botIa.ts` (55a) — `decidirAcaoBot` (heurística por personagem + flags)
- `botIaFallbacks.ts` (55b) — retry limitado por motivo recuperável
- `replayExport.ts` (56a) — serialização determinística
- `replayPlayer.ts` (56b) — cursor de navegação turno a turno

## 4. UI (51–54 + 57 + fim-partida)

- `ReguaDistancia.tsx` (51) — barra 0–12 casas com highlight de alcance
- `ModalReacao.tsx` (52) — auto-passa se nada ativável (não trava)
- `PainelShikigami.tsx` (53) — visível só com Mestre de Shikigami + token ativo
- `FeedbackRecurso.tsx` (54) — cores canônicas PV/EA/barreira
- `ArenaCombateTatico.tsx` (57) — modos 1v1/CPU/replay
- `ModalFimPartida.tsx` (20) — vencedor, resumo, export replay, reiniciar

## 5. Skills por personagem

**Gojo**: azul (6 casas), azul-super-avanco (ignora mitigação), azul-torcer, reversao-de-feitico, vermelho (1.5× vs espírito), vazio-roxo (10 casas).
**Nanami**: proporcao-7-3 (crítico + ignora 70% def), hora-extra (1.5× em pacto).
**Megumi**: cortina-de-ocultacao (barreira nível 2).
**Nobara**: atirar-prego, grampo, boneco-de-palha (handlers existentes).
**Yuji**: sem skills exclusivas — pipeline padrão.

## 6. Testes (58a/b — vitest)

- `tatico.test.ts` — posicionamento + shikigami + reação
- `tatico-b.test.ts` — skills + condição + bot + fallbacks

## 7. Dívidas técnicas conhecidas

- **50b** — reação + flags de dano no `acao.ts` (precisa patch)
- **Patch docs base** — `tasks.md`/`documentacao.md`/`README.md` não tocados
- **Skill via arte_marcial** — `acaoArteMarcial` só aceita `cartas_mao`; estender para `ficha.skills`
- **Replay** — navegação sobre logs (não re-executa)
- **`tecnica_sem_casas_exatas`** — técnicas `alcance:'casas'` sem `casas_exatas` só acertam em dist=0

## 8. Como rodar

```bash
npx vitest run     # se vitest
npm test           # se jest
npx tsc --noEmit   # tipos