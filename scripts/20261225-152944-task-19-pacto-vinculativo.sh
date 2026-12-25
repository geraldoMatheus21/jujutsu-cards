#!/usr/bin/env bash
# task-19-write.sh — cria src/engine/pactoVinculativo.ts
set -euo pipefail

echo "==> task-19-write: engine/pactoVinculativo.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/pactoVinculativo.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Mecânica do Pacto Vinculativo — Jujutsu Cards.
 *
 * Regras (rules-global.pacto_vinculativo + spec):
 *   - Só feiticeiros com "Pacto" em `2_categoria_taxonomica` são elegíveis.
 *   - Uso único (uso_unico: true) — ativar 2x lança erro.
 *   - Ao ativar: seta `pacto_vinculativo_usado = true` e
 *     `pacto_vinculativo_ativo = true`.
 *   - Efeitos: revela o feitiço (implícito no flag `usado`), buffa o feitiço
 *     levemente e aumenta o status base (PV/EA/DEF/ATK) da restrição.
 *   - "Pode ser permanente": vem de rules-global.pacto_vinculativo.pode_ser_permanente.
 *     Default = true. Sobrescrevível via `opts.permanente`.
 *
 * Os buffs são expostos como constantes (BUFF_FEITICO_MULT e
 * BUFF_STATUS_RESTRICAO_MULT) e devolvidos em `AtivacaoResult.buffs`. O
 * chamador (motor de dano / UI) aplica conforme a semântica de cada um:
 *   - feitico_mult     → multiplica dano/efeito das skills
 *   - status_restricao_mult → multiplica pv_base / ea_base / def_base / atk_base
 */

import rulesGlobal from '../../data/config/rules-global.json';

export interface PersonagemPacto {
  id: string;
  name: string;
  schema_slots: {
    '2_categoria_taxonomica': string[];
    [key: string]: unknown;
  };
  skills: Array<{ id: string; [key: string]: unknown }>;
  pacto_vinculativo_usado: boolean;
  pacto_vinculativo_ativo: boolean;
}

/** Placeholders — "levemente" e "aumento do status base da restrição". */
export const BUFF_FEITICO_MULT = 1.10;
export const BUFF_STATUS_RESTRICAO_MULT = 1.20;

export interface BuffsPacto {
  feitico_mult: number;
  status_restricao_mult: number;
}

export interface AtivacaoOpts {
  /** Sobrescreve o default do rules-global (pode_ser_permanente). */
  permanente?: boolean;
}

export interface AtivacaoResult {
  personagem: PersonagemPacto;
  /** Se o pacto ficou permanente (não pode ser desativado depois). */
  permanente: boolean;
  /** Multiplicadores a aplicar em skill/status pelo chamador. */
  buffs: BuffsPacto;
}

function cfgPacto(): { pode_ser_permanente?: boolean; uso_unico?: boolean } {
  return ((rulesGlobal as any).pacto_vinculativo ?? {}) as {
    pode_ser_permanente?: boolean;
    uso_unico?: boolean;
  };
}

function temCategoriaPacto(p: PersonagemPacto): boolean {
  const cats = p.schema_slots?.['2_categoria_taxonomica'] ?? [];
  return cats.some((c) => typeof c === 'string' && c.toLowerCase() === 'pacto');
}

/** Elegível: tem "Pacto" em `2_categoria_taxonomica`. */
export function elegivel(p: PersonagemPacto): boolean {
  return temCategoriaPacto(p);
}

/** Já foi usado? (uso único) */
export function foiUsado(p: PersonagemPacto): boolean {
  return p.pacto_vinculativo_usado === true;
}

/** Está ativo agora? (buff valendo) */
export function estaAtivo(p: PersonagemPacto): boolean {
  return p.pacto_vinculativo_ativo === true;
}

/** Pode ativar? = elegível && !usado. */
export function podeAtivar(p: PersonagemPacto): boolean {
  return elegivel(p) && !foiUsado(p);
}

/** Retorna os multiplicadores atuais (para o motor/UI consultar). */
export function buffsPacto(): BuffsPacto {
  return {
    feitico_mult: BUFF_FEITICO_MULT,
    status_restricao_mult: BUFF_STATUS_RESTRICAO_MULT,
  };
}

/**
 * Ativa o Pacto Vinculativo (uso único).
 * - Lança se não for elegível ou se já foi usado.
 * - Lança se `opts.permanente=true` e `rules-global.pode_ser_permanente=false`.
 * - Retorna o personagem com as flags atualizadas + permanente + buffs.
 */
export function ativar(
  p: PersonagemPacto,
  opts: AtivacaoOpts = {}
): AtivacaoResult {
  if (!elegivel(p)) {
    throw new Error(
      `Pacto Vinculativo: "${p.name}" não tem categoria "Pacto" em 2_categoria_taxonomica.`
    );
  }
  if (foiUsado(p)) {
    throw new Error(
      `Pacto Vinculativo: "${p.name}" já usou o pacto (uso único).`
    );
  }
  const cfg = cfgPacto();
  const permitePermanente = cfg.pode_ser_permanente === true;
  if (opts.permanente === true && !permitePermanente) {
    throw new Error(
      `Pacto Vinculativo: "permanente=true" não permitido (pode_ser_permanente=false no rules-global).`
    );
  }
  const permanente = opts.permanente ?? permitePermanente;

  const novo: PersonagemPacto = {
    ...p,
    pacto_vinculativo_usado: true,
    pacto_vinculativo_ativo: true,
  };

  return {
    personagem: novo,
    permanente,
    buffs: buffsPacto(),
  };
}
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