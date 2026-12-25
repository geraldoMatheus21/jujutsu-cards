#!/usr/bin/env bash
# task-17-write.sh — atualiza as 5 fichas: +12_nivel_luta +flags pacto
set -euo pipefail

echo "==> task-17-write: 5 fichas (+12_nivel_luta +pacto flags)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
CHAR_DIR="$RAIZ/data/characters"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

atualizar() {
  local file="$1"
  if [ -e "$file" ]; then
    if cmp -s "$TMP" "$file"; then
      echo "SKIP: $file"
      return 0
    fi
    echo "AVISO: atualizando $file (diff abaixo)" >&2
    diff -u "$file" "$TMP" >&2 || true
  else
    mkdir -p "$(dirname "$file")"
  fi
  cp "$TMP" "$file"
}

# --- 01 Yuji ---
cat > "$TMP" <<'EOF'
{
  "id": "yuji-itadori-morte-feto",
  "name": "Yuji Itadori",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "1º Grau",
    "2_categoria_taxonomica": ["Feiticeiro", "Receptáculo"],
    "3_pv_base": 38,
    "4_ea_base": 60,
    "5_def_base": 6,
    "6_atk_base": 8,
    "7_manipulacao_ea": "Grau 1",
    "8_vocacao": ["Artes Marciais", "Esquiva"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": "faca-amaldicoada",
      "deck_capacity": "padrao",
      "pending_tasks": []
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    },
    "12_nivel_luta": "1º Grau"
  },
  "nivel_barreira": 0,
  "skills": [],
  "pacto_vinculativo_usado": false,
  "pacto_vinculativo_ativo": false
}
EOF
atualizar "$CHAR_DIR/01-yuji-itadori-morte-feto.json"

# --- 02 Megumi ---
cat > "$TMP" <<'EOF'
{
  "id": "megumi-fushiguro-morte-feto",
  "name": "Megumi Fushiguro",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "2º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 28,
    "4_ea_base": 70,
    "5_def_base": 4,
    "6_atk_base": 6,
    "7_manipulacao_ea": "2º Grau",
    "8_vocacao": ["Artes Marciais", "Mestre de Shikigami"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": null,
      "deck_capacity": "padrao",
      "pending_tasks": []
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    },
    "12_nivel_luta": "2º Grau"
  },
  "nivel_barreira": 2,
  "skills": [
    {
      "id": "cortina-de-ocultacao",
      "nome": "Cortina de Ocultação",
      "descricao": "Ergue cortina sobre a área; aciona nivel_barreira: 2 (verde-esmeralda).",
      "efeito": { "nivel_barreira": 2 }
    }
  ],
  "pacto_vinculativo_usado": false,
  "pacto_vinculativo_ativo": false
}
EOF
atualizar "$CHAR_DIR/02-megumi-fushiguro-morte-feto.json"

# --- 03 Nobara ---
cat > "$TMP" <<'EOF'
{
  "id": "nobara-kugisaki-morte-feto",
  "name": "Nobara Kugisaki",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "2º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 28,
    "4_ea_base": 55,
    "5_def_base": 4,
    "6_atk_base": 6,
    "7_manipulacao_ea": "2º Grau",
    "8_vocacao": ["Feitiço"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": "martelo",
      "deck_capacity": "pregos-e-boneco",
      "pending_tasks": []
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    },
    "12_nivel_luta": "2º Grau"
  },
  "nivel_barreira": 0,
  "skills": [
    {
      "id": "atirar-prego",
      "nome": "Atirar Prego",
      "descricao": "Disparo com ou sem EA; pregos sem EA não podem ativar o Grampo.",
      "efeito": { "marca_prego": true, "permite_ea": true, "com_ea_hab_grampo": true }
    },
    {
      "id": "grampo",
      "nome": "Grampo (Hairpin)",
      "descricao": "Detona os pregos marcados com EA cravados no alvo. Bloqueado se o prego não tem EA.",
      "efeito": { "requer_prego_com_ea": true, "detona_marcas": true }
    },
    {
      "id": "boneco-de-palha",
      "nome": "Boneco de Palha (Ressonância)",
      "descricao": "Dano remoto ao acertar/marcar um prego no inimigo; curta, média e longa distância.",
      "efeito": { "alcances": ["curta", "media", "longa"], "requer_marca_prego": true }
    }
  ],
  "pacto_vinculativo_usado": false,
  "pacto_vinculativo_ativo": false
}
EOF
atualizar "$CHAR_DIR/03-nobara-kugisaki-morte-feto.json"

# --- 04 Nanami ---
cat > "$TMP" <<'EOF'
{
  "id": "kento-nanami-morte-feto",
  "name": "Kento Nanami",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "1º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 40,
    "4_ea_base": 90,
    "5_def_base": 7,
    "6_atk_base": 8,
    "7_manipulacao_ea": "1º Grau",
    "8_vocacao": ["Artes Marciais", "Técnica Inata"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": "lamina-cega-em-pano",
      "deck_capacity": "padrao",
      "pending_tasks": []
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    },
    "12_nivel_luta": "1º Grau"
  },
  "nivel_barreira": 0,
  "skills": [
    {
      "id": "proporcao-7-3",
      "nome": "Proporção 7:3",
      "descricao": "Ponto fraco em 7:3 do alvo; golpe crítico ao acertar a proporção.",
      "efeito": { "ponto_fraco": [7, 3] }
    },
    {
      "id": "hora-extra-restricao",
      "nome": "Hora Extra / Restrição",
      "descricao": "Ativa modo de restrição; bônus de ataque durante a janela ativa.",
      "efeito": { "modo_restricao": true }
    }
  ],
  "pacto_vinculativo_usado": false,
  "pacto_vinculativo_ativo": false
}
EOF
atualizar "$CHAR_DIR/04-kento-nanami-morte-feto.json"

# --- 05 Gojo ---
cat > "$TMP" <<'EOF'
{
  "id": "satoru-gojo-primeira-temporada",
  "name": "Satoru Gojo",
  "arc": "Primeira Temporada",
  "schema_slots": {
    "1_grau": "Especial",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 80,
    "4_ea_base": 250,
    "5_def_base": 14,
    "6_atk_base": 16,
    "7_manipulacao_ea": "Especial",
    "8_vocacao": ["Feitiço", "Artes Marciais"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": null,
      "deck_capacity": "padrao",
      "pending_tasks": ["padronizar-contador-turnos-azul-torcer"]
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    },
    "12_nivel_luta": "Especial"
  },
  "nivel_barreira": 4,
  "skills": [
    {
      "id": "rikugan",
      "nome": "Rikugan",
      "descricao": "Leitura e eficiência de técnica; otimiza custo de EA.",
      "efeito": { "eficiencia_ea": true }
    },
    {
      "id": "mugen",
      "nome": "Mugen / Infinito",
      "descricao": "Liga automaticamente com o 11_estado_ea_switch (sem intervalo de turno). Cria escudo de mitigação em camadas e reduz 40% de qualquer gasto de EA, feitiço ou ação enquanto ativo.",
      "efeito": {
        "auto_com_switch": true,
        "escudo_camadas": true,
        "custo_ea_mult": 0.60
      }
    },
    {
      "id": "azul",
      "nome": "Azul",
      "descricao": "Empurra o inimigo até 6 casas (respeitando o limite da barreira) ou puxa um inimigo a até 6 casas para a frente do Gojo.",
      "efeito": { "casas": 6, "modos": ["empurrar", "puxar"] }
    },
    {
      "id": "azul-super-avanco",
      "nome": "Azul — Super Avanço",
      "descricao": "Soco reforçado que ignora EA e causa dano alto direto na vitalidade, seguindo os golpes inatos de artes marciais no nível Especial.",
      "efeito": { "ignora_ea": true, "dano_vitalidade_direto": true, "nivel_especial": true }
    },
    {
      "id": "azul-torcer",
      "nome": "Azul — Torcer",
      "descricao": "Dano alto definido na mesa; alvo fica 4 rounds sem atacar — sem cura/reversão, morre após 3 rodadas.",
      "efeito": {
        "turnos_sem_atacar": 4,
        "morte_apos_rodadas": 3,
        "sem_cura": true,
        "pendencia": "padronizar-contador-turnos"
      }
    },
    {
      "id": "reversao-de-feitico",
      "nome": "Reversão de Feitiço",
      "descricao": "Cura/reversão de dano.",
      "efeito": { "cura": true }
    },
    {
      "id": "vermelho",
      "nome": "Vermelho",
      "descricao": "Custo equivalente à reversão; raio de dano alto + dano bônus em espíritos amaldiçoados (incluindo Choso e fetos das Pinturas da Morte).",
      "efeito": {
        "custo_equivalente": "reversao-de-feitico",
        "raio_dano_alto": true,
        "bonus_espiritos_amaldicoados": true
      }
    },
    {
      "id": "vazio-roxo",
      "nome": "Vazio Roxo",
      "descricao": "Junção de Azul + Vermelho; projétil em linha reta com alcance de 10 casas e dano elevado.",
      "efeito": { "composicao": ["azul", "vermelho"], "alcance_casas": 10 }
    }
  ],
  "pacto_vinculativo_usado": false,
  "pacto_vinculativo_ativo": false
}
EOF
atualizar "$CHAR_DIR/05-satoru-gojo-primeira-temporada.json"

echo "OK: 5 fichas atualizadas"