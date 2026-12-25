#!/usr/bin/env bash
# task-11-write.sh — cria src/engine/prego.ts
set -euo pipefail

echo "==> task-11-write: engine/prego.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/prego.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Fluxo Atirar Prego → Grampo (Nobara Kugisaki) — Jujutsu Cards.
 *
 * Regras (spec §6.3 + skill effects):
 *   - Atirar Prego: disparo com ou sem EA. Cria um prego cravado no alvo.
 *     O prego fica marcado com EA se e somente se o disparo foi com EA.
 *   - Grampo (Hairpin): detona os pregos MARCADOS COM EA cravados no alvo.
 *     - Bloqueado se o alvo não tem nenhum prego cravado → 'alvo_sem_prego'
 *     - Bloqueado se o alvo tem prego(s) mas nenhum com EA → 'sem_prego_com_ea'
 *     - Sucesso: consome (remove) todos os pregos com EA; pregos sem EA ficam.
 *   - Boneco de Palha (Ressonância): dano remoto ao acertar/marcar um prego
 *     no inimigo, em alcance curta/média/longa. NÃO consome pregos.
 *
 * Modelo de estado:
 *   EstadoAlvo = { alvo_id, pregos: Prego[] }
 *   Prego      = { id, marcado_ea, cravado }
 *
 * Este módulo não aplica dano — o dano do Grampo e do Boneco é definido na
 * mesa e deve ser aplicado via engine/mitigacao.ts.
 */

export type Alcance = 'curta' | 'media' | 'longa';

export const ALCANCES_VALIDOS: readonly Alcance[] = ['curta', 'media', 'longa'];

export interface Prego {
  id: string;
  marcado_ea: boolean;
  cravado: true;
}

export interface EstadoAlvo {
  alvo_id: string;
  pregos: Prego[];
}

export interface AtirarPregoInput {
  com_ea: boolean;
  /** Opcional: id determinístico (útil em testes). Ausente → gera sequencial. */
  prego_id?: string;
}

export interface AtirarPregoResult {
  estado: EstadoAlvo;
  prego: Prego;
}

export type GrampoMotivo = 'alvo_sem_prego' | 'sem_prego_com_ea';

export interface GrampoResult {
  ok: boolean;
  motivo?: GrampoMotivo;
  pregos_detonados: number;
  estado_pos: EstadoAlvo;
}

export interface BonecoResult {
  ok: boolean;
  motivo?: 'alvo_sem_prego';
  alcance: Alcance;
  pregos_marcados: number;
  estado_pos: EstadoAlvo;
}

let contadorPrego = 0;

function gerarPregoId(): string {
  contadorPrego += 1;
  return `prego-${contadorPrego}`;
}

export function criarEstadoAlvo(alvo_id: string): EstadoAlvo {
  return { alvo_id, pregos: [] };
}

/**
 * Atira um prego no alvo. Cria o prego cravado e o adiciona ao estado.
 * Se `estado` for null, inicializa um novo para `alvo_id`.
 * Se `estado.alvo_id` divergir de `alvo_id`, lança erro.
 */
export function atirarPrego(
  estado: EstadoAlvo | null,
  alvo_id: string,
  input: AtirarPregoInput
): AtirarPregoResult {
  if (estado !== null && estado.alvo_id !== alvo_id) {
    throw new Error(
      `Atirar Prego: alvo divergente (recebido "${alvo_id}", estado é de "${estado.alvo_id}")`
    );
  }
  const prego: Prego = {
    id: input.prego_id ?? gerarPregoId(),
    marcado_ea: input.com_ea,
    cravado: true,
  };
  const base = estado ?? criarEstadoAlvo(alvo_id);
  const estado_pos: EstadoAlvo = {
    alvo_id: base.alvo_id,
    pregos: [...base.pregos, prego],
  };
  return { estado: estado_pos, prego };
}

/**
 * Grampo (Hairpin): detona os pregos com EA cravados no alvo.
 * Pregos sem EA permanecem cravados.
 */
export function grampo(estado: EstadoAlvo): GrampoResult {
  if (estado.pregos.length === 0) {
    return { ok: false, motivo: 'alvo_sem_prego', pregos_detonados: 0, estado_pos: estado };
  }
  const com_ea = estado.pregos.filter((p) => p.marcado_ea);
  if (com_ea.length === 0) {
    return { ok: false, motivo: 'sem_prego_com_ea', pregos_detonados: 0, estado_pos: estado };
  }
  const restantes = estado.pregos.filter((p) => !p.marcado_ea);
  return {
    ok: true,
    pregos_detonados: com_ea.length,
    estado_pos: { alvo_id: estado.alvo_id, pregos: restantes },
  };
}

/**
 * Boneco de Palha (Ressonância): dano remoto com base em prego cravado.
 * Não consome pregos — o prego fica disponível para reutilização.
 * `alcance` deve ser 'curta' | 'media' | 'longa'; valor inválido lança.
 */
export function bonecoDePalha(estado: EstadoAlvo, alcance: string): BonecoResult {
  if (!ALCANCES_VALIDOS.includes(alcance as Alcance)) {
    throw new Error(
      `Boneco de Palha: alcance inválido "${alcance}" (use curta/media/longa)`
    );
  }
  const alc = alcance as Alcance;
  if (estado.pregos.length === 0) {
    return { ok: false, motivo: 'alvo_sem_prego', alcance: alc, pregos_marcados: 0, estado_pos: estado };
  }
  return {
    ok: true,
    alcance: alc,
    pregos_marcados: estado.pregos.length,
    estado_pos: estado,
  };
}

/** UI helper: Grampo disponível? (há ao menos um prego com EA cravado) */
export function podeUsarGrampo(estado: EstadoAlvo | null): boolean {
  if (!estado) return false;
  return estado.pregos.some((p) => p.marcado_ea);
}

/** UI helper: Boneco disponível? (há ao menos um prego cravado) */
export function podeUsarBoneco(estado: EstadoAlvo | null): boolean {
  if (!estado) return false;
  return estado.pregos.length > 0;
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