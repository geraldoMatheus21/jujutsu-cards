#!/usr/bin/env bash
# task-25-write.sh — atualiza src/engine/pactoVinculativo.ts
# Importa BUFF_* do rules-global + desativar() + permanência persistida
set -euo pipefail

echo "==> task-25-write: engine/pactoVinculativo.ts (buffs externos + desativar)"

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
 *   - Ao ativar: seta `pacto_vinculativo_usado = true`,
 *     `pacto_vinculativo_ativo = true` e `pacto_vinculativo_permanente`
 *     (default = pode_ser_permanente do rules-global).
 *   - Efeitos: revela o feitiço (implícito em `usado`), buffa o feitiço
 *     levemente e aumenta o status base (PV/EA/DEF/ATK) da restrição.
 *   - Desativação (task 25): `desativar(p)` só funciona em pacts ATIVOS
 *     e NÃO-permanentes. Retorna o personagem com `ativo: false` + os
 *     buffs que deixam de valer. `usado` permanece true (uso único não
 *     reseta). Lança em pacto permanente, inativo, ou não-elegível.
 *
 * Buffs são lidos de rules-global.pacto_vinculativo.{BUFF_FEITICO_MULT,
 * BUFF_STATUS_RESTRICAO_MULT} (task 24). Fallback se ausentes.
 *
 * O motor não aplica/desfaz stats diretamente — `ativar` devolve `buffs`
 * pra o chamador aplicar; `desativar` devolve `buffs_removidos` pra o
 * chamador reverter. Sem efeitos colaterais nos atributos base da ficha.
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
  /** Persistido em `ativar`. Ausente/undefined = não-permanente. */
  pacto_vinculativo_permanente?: boolean;
}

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

export interface DesativacaoResult {
  personagem: PersonagemPacto;
  /** Multiplicadores que deixam de valer. */
  buffs_removidos: BuffsPacto;
}

const BUFF_FEITICO_FALLBACK = 1.10;
const BUFF_STATUS_FALLBACK = 1.20;

interface PactoCfg {
  pode_ser_permanente?: boolean;
  uso_unico?: boolean;
  BUFF_FEITICO_MULT?: number;
  BUFF_STATUS_RESTRICAO_MULT?: number;
}

function cfgPacto(): PactoCfg {
  return ((rulesGlobal as any).pacto_vinculativo ?? {}) as PactoCfg;
}

function temCategoriaPacto(p: PersonagemPacto): boolean {
  const cats = p.schema_slots?.['2_categoria_taxonomica'] ?? [];
  return cats.some(
    (c) => typeof c === 'string' && c.toLowerCase() === 'pacto'
  );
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

/** É permanente? (não pode ser desativado) */
export function ehPermanente(p: PersonagemPacto): boolean {
  return p.pacto_vinculativo_permanente === true;
}

/** Pode ativar? = elegível && !usado. */
export function podeAtivar(p: PersonagemPacto): boolean {
  return elegivel(p) && !foiUsado(p);
}

/** Pode desativar? = ativo && !permanente. (botão de desativar usa isto) */
export function podeDesativar(p: PersonagemPacto): boolean {
  return estaAtivo(p) && !ehPermanente(p);
}

/** Lê os buffs do rules-global (task 24). Fallback se ausentes. */
export function buffsPacto(): BuffsPacto {
  const cfg = cfgPacto();
  return {
    feitico_mult:
      typeof cfg.BUFF_FEITICO_MULT === 'number'
        ? cfg.BUFF_FEITICO_MULT
        : BUFF_FEITICO_FALLBACK,
    status_restricao_mult:
      typeof cfg.BUFF_STATUS_RESTRICAO_MULT === 'number'
        ? cfg.BUFF_STATUS_RESTRICAO_MULT
        : BUFF_STATUS_FALLBACK,
  };
}

/**
 * Ativa o Pacto Vinculativo (uso único).
 * - Lança se não for elegível ou se já foi usado.
 * - Lança se `opts.permanente=true` e `rules-global.pode_ser_permanente=false`.
 * - Persiste `pacto_vinculativo_permanente` no personagem.
 * - Retorna personagem atualizado + permanente + buffs a aplicar.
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
    pacto_vinculativo_permanente: permanente,
  };

  return {
    personagem: novo,
    permanente,
    buffs: buffsPacto(),
  };
}

/**
 * Desativa um pacto ATIVO e NÃO-permanente.
 * - Lança se não estiver ativo — nada a desativar.
 * - Lança se for permanente — não pode ser revertido.
 * - `usado` permanece true (uso único não reseta).
 * - Retorna os buffs que deixam de valer (para o chamador reverter).
 * - Sem efeitos colaterais nos atributos base da ficha.
 */
export function desativar(p: PersonagemPacto): DesativacaoResult {
  if (!estaAtivo(p)) {
    throw new Error(
      `Pacto Vinculativo: "${p.name}" não está ativo — nada a desativar.`
    );
  }
  if (ehPermanente(p)) {
    throw new Error(
      `Pacto Vinculativo: "${p.name}" é permanente — não pode ser desativado.`
    );
  }
  const novo: PersonagemPacto = {
    ...p,
    pacto_vinculativo_ativo: false,
  };
  return {
    personagem: novo,
    buffs_removidos: buffsPacto(),
  };
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "AVISO: atualizando $FILE (diff abaixo; git preserva versão anterior)" >&2
  diff -u "$FILE" "$TMP" >&2 || true
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE atualizado"