#!/usr/bin/env bash
# task-21-write.sh — cria docs/tasks.md
set -euo pipefail

echo "==> task-21-write: docs/tasks.md"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/docs/tasks.md"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
# Tasks — Jujutsu Cards

Catálogo de todas as tasks executadas na esteira da Nuvem Espirituosa + sugestões para as próximas.

## Convenções

- Cada task = dois scripts: `<task>-write.sh` (cria/atualiza o arquivo) + `<task>-commit.sh` (commita só esse arquivo).
- Scripts ficam em `scripts/`.
- Padrão bash: `set -euo pipefail`, `RAIZ="$(cd "$(dirname "$0")/.." && pwd)"`, `mktemp` + `cmp` + `diff` + `exit 1` (overwrite seguro), idempotência (rodar 2× dá `SKIP`).

## Executadas (1–20)

### Bloco 1 — Seed (dados)

| # | Nome | Arquivo | Descrição |
|---|---|---|---|
| 1 | rules-global base | `data/config/rules-global.json` | Tabelas de grau, ajustes por vocação, fórmulas (mitigação/switch/Mugen), cores, shikigamis |
| 2 | ficha 01 Yuji | `data/characters/01-yuji-itadori-morte-feto.json` | 11 slots, `nivel_barreira: 0`, `skills: []` |
| 3 | ficha 02 Megumi | `data/characters/02-megumi-fushiguro-morte-feto.json` | `nivel_barreira: 2`, skill Cortina de Ocultação |
| 4 | ficha 03 Nobara | `data/characters/03-nobara-kugisaki-morte-feto.json` | martelo equipado, skills prego/grampo/boneco |
| 5 | ficha 04 Nanami | `data/characters/04-kento-nanami-morte-feto.json` | lâmina cega em pano, Proporção 7:3 + Hora Extra |
| 6 | ficha 05 Gojo | `data/characters/05-satoru-gojo-primeira-temporada.json` | `nivel_barreira: 4`, 8 skills (Rikugan, Mugen, Azul…) |
| 7 | manifesto | `data/decks/morte-do-feto-seed.json` | enumera as 5 fichas + `rules_ref` |

### Bloco 2 — Engine (motor)

| # | Nome | Arquivo | Descrição |
|---|---|---|---|
| 8 | mitigação | `src/engine/mitigacao.ts` | Fórmula LoL (`dano * 10/(10+def)`) + switch EA + bloqueio + escudo |
| 9 | switch EA | `src/engine/switchEa.ts` | Toggle ON/OFF + auto-Mugen do Gojo (`custo_ea_mult: 0.60`) |
| 10 | Azul — Torcer | `src/engine/torcer.ts` | Contador 4 rounds sem atacar / morte após 3 rodadas |
| 11 | Prego → Grampo | `src/engine/prego.ts` | Máquina de estado: pregos marcados com EA, bloqueio de Grampo |
| 18 | deck | `src/engine/deck.ts` | Criação, embaralhamento, saque e distribuição por turno |
| 19 | Pacto Vinculativo | `src/engine/pactoVinculativo.ts` | Elegibilidade, uso único, flags, buffs |
| 20 | Barreira Encomendada | `src/engine/barreiraEncomendada.ts` | HP + resistência + aplicação de dano |

### Bloco 3 — UI

| # | Nome | Arquivo | Descrição |
|---|---|---|---|
| 12 | Card Personagem | `src/components/CardPersonagem.tsx` | Página 1 (2 colunas, foguinho, barreira, skills) |
| 13 | Tabela Probabilidade | `src/components/TabelaProbabilidade.tsx` | Página 2 (tabela por grau + rolagem + probabilidade) |

### Bloco 4 — Dados (revisões)

| # | Nome | Arquivo | Descrição |
|---|---|---|---|
| 14 | Regras da faca + raridade | `data/config/rules-global.json` | Ferramentas amaldiçoadas (EA sempre ativa) + raridade + `faca-amaldicoada` |
| 14b | 7 tiers + 3 graus | `data/config/rules-global.json` | 7 graus (4º … Especial Calamidade), 7 tiers de raridade, ranges interpolados |
| 15 | Ficha Yuji | `data/characters/01-yuji-itadori-morte-feto.json` | `pending_tasks: []` |
| 15b | Ficha Yuji | `data/characters/01-yuji-itadori-morte-feto.json` | `equipped_weapon: "faca-amaldicoada"` |
| 16 | Schema de cartas + nivel_luta | `data/config/rules-global.json` | 10 tipos de carta, 4 artes marciais (esqueleto), distribuição, `nivel_luta`, `barreira_encomendada`, `pacto_vinculativo` |
| 17 | 5 fichas | `data/characters/*.json` | `12_nivel_luta` + flags `pacto_vinculativo_usado`/`ativo` |

## Docs (21–23 — esta entrega)

| # | Nome | Arquivo |
|---|---|---|
| 21 | Catálogo de tasks | `docs/tasks.md` (este arquivo) |
| 22 | Documentação do estado | `docs/documentacao.md` |
| 23 | README | `README.md` |

## Sugeridas (não executadas)

| # | Nome | Descrição | Bloqueio |
|---|---|---|---|
| 24 | UI Pacto Vinculativo | Botão one-time no painel do player | definir onde fica o painel |
| 25 | `App.tsx` | Tabs Página 1/2 + loader das fichas | decidir Vite vs fetch |
| 26 | Testes unitários | Vitest/Jest dos 7 módulos do motor | nenhum |

### Sugestões menores (27+)

- Mover `BUFF_FEITICO_MULT`/`BUFF_STATUS_RESTRICAO_MULT` do `pactoVinculativo.ts` pro `rules-global.json`.
- Implementar `desativar(p)` pro Pacto não-permanente.
- Tuning de `faca-amaldicoada.efeito.dano_ea_mult` (1.5 é placeholder).
- Curva própria de `nivel_luta` (hoje compartilha os multiplicadores do `switch_ea_mult`).
- Helper `mitigarComSwitch` em `mitigacao.ts` (integração com `switchEa.ts`).

## Bloqueadas em dados (você)

| O quê | Onde |
|---|---|
| 4 artes marciais × 4 técnicas | `rules-global.cartas.artes_marciais.artes` (hoje vazio) |
| `reacao` (carta por carta) | `cartas.tipos.reacao` (pendente) |
| `condicao` (eventos) | `cartas.tipos.condicao` (pendente) |
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"