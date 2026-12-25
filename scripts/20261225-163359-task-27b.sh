#!/usr/bin/env bash
# task-27b-write.sh — atualiza src/engine/torcer.ts
# Guarda sem_cura (bloqueia cura convencional) + sangramento_ativo + via de cura
set -euo pipefail

echo "==> task-27b-write: engine/torcer.ts (+sem_cura guard +sangramento_ativo)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/torcer.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Contador de turnos do "Azul — Torcer" (Satoru Gojo) — Jujutsu Cards.
 *
 * Efeito no alvo:
 *   - 4 rounds sem atacar (turnos_sem_atacar)
 *   - sangramento residual ativo (sangramento_ativo: true enquanto ATIVO)
 *   - morte após 3 rodadas se não houver reversão de técnica amaldiçoada
 *     apropriada (morte_apos_rodadas)
 *
 * Ordem de eventos (valores padrão 4/3):
 *   aplicado → 4/3 (silenciado, sangrando)
 *     tick    → 3/2
 *     tick    → 2/1
 *     tick    → 1/0 → MORTO
 *
 * Guarda sem_cura (task 27):
 *   - Quando a skill traz sem_cura=true, cura convencional (técnica de cura
 *     comum, regeneração passiva) é BLOQUEADA enquanto Torcer está ATIVO.
 *   - Reversão de técnica amaldiçoada apropriada (`via: 'reversao'`) sempre
 *     passa — é a exceção explícita da spec.
 *   - `curarTorcer(status, via)` retorna status inalterado quando a cura é
 *     bloqueada (não lança erro — é um no-op intencional).
 *   - Helpers `podeCurarComConvencional` / `podeCurarComReversao` para o
 *     motor/UI consultar antes de tentar.
 *
 * A engine não aplica dano de sangramento aqui — o sangramento é a própria
 * contagem regressiva de `rodadas_ate_morte_restantes`. O dano alto do Azul
 * — Torcer (definido na mesa) é aplicado pelo módulo de mitigação (task 8/26).
 */

export type TorcerEstado = 'ATIVO' | 'CURADO' | 'MORTO';

export type ViaCura = 'convencional' | 'reversao';

export interface TorcerEfeito {
  turnos_sem_atacar: number;
  morte_apos_rodadas: number;
  /** Flag da skill. true → cura convencional bloqueada enquanto ATIVO. */
  sem_cura?: boolean;
}

export interface TorcerStatus {
  alvo_id: string;
  estado: TorcerEstado;
  turnos_sem_atacar_restantes: number;
  rodadas_ate_morte_restantes: number;
  /** Rodada em que o efeito foi aplicado (para auditoria/log). */
  rodada_aplicacao: number;
  efeito_original: TorcerEfeito;
  /** Sangramento residual ativo — true enquanto ATIVO; false em CURADO/MORTO. */
  sangramento_ativo: boolean;
}

export const TORCER_TURNOS_PADRAO = 4;
export const TORCER_RODADAS_MORTE_PADRAO = 3;

/** Aplica o efeito no alvo. Retorna o estado inicial ATIVO (com sangramento). */
export function aplicarTorcer(
  alvo_id: string,
  rodada_atual: number,
  efeito: Partial<TorcerEfeito> = {}
): TorcerStatus {
  const cfg: TorcerEfeito = {
    turnos_sem_atacar: efeito.turnos_sem_atacar ?? TORCER_TURNOS_PADRAO,
    morte_apos_rodadas: efeito.morte_apos_rodadas ?? TORCER_RODADAS_MORTE_PADRAO,
    sem_cura: efeito.sem_cura ?? false,
  };
  if (cfg.turnos_sem_atacar <= 0 || cfg.morte_apos_rodadas <= 0) {
    throw new Error(
      `Azul — Torcer: parâmetros inválidos (turnos_sem_atacar=${cfg.turnos_sem_atacar}, morte_apos_rodadas=${cfg.morte_apos_rodadas})`
    );
  }
  return {
    alvo_id,
    estado: 'ATIVO',
    turnos_sem_atacar_restantes: cfg.turnos_sem_atacar,
    rodadas_ate_morte_restantes: cfg.morte_apos_rodadas,
    rodada_aplicacao: rodada_atual,
    efeito_original: cfg,
    sangramento_ativo: true,
  };
}

/**
 * Avança uma rodada no contador. Decrementa ambos os contadores.
 * Quando rodadas_ate_morte_restantes chega a 0, estado vira MORTO
 * e sangramento_ativo vira false. No-op se já CURADO ou MORTO.
 */
export function avancarRodada(status: TorcerStatus): TorcerStatus {
  if (status.estado !== 'ATIVO') return status;

  const turnos = Math.max(0, status.turnos_sem_atacar_restantes - 1);
  const rodadas = Math.max(0, status.rodadas_ate_morte_restantes - 1);

  if (rodadas <= 0) {
    return {
      ...status,
      estado: 'MORTO',
      turnos_sem_atacar_restantes: turnos,
      rodadas_ate_morte_restantes: 0,
      sangramento_ativo: false,
    };
  }
  return {
    ...status,
    turnos_sem_atacar_restantes: turnos,
    rodadas_ate_morte_restantes: rodadas,
  };
}

/**
 * Pode aplicar cura convencional? (técnica de cura comum, regeneração passiva)
 * Bloqueado quando ATIVO e sem_cura=true. Fora de ATIVO (CURADO/MORTO/sem
 * efeito) → true (cura normal segue seu curso).
 */
export function podeCurarComConvencional(status: TorcerStatus | null): boolean {
  if (!status || status.estado !== 'ATIVO') return true;
  return status.efeito_original.sem_cura !== true;
}

/**
 * Pode aplicar reversão de técnica amaldiçoada? (exceção explícita da spec)
 * Sempre passa enquanto o alvo não estiver MORTO. Em MORTO → false (não revive).
 */
export function podeCurarComReversao(status: TorcerStatus | null): boolean {
  if (!status) return true;
  if (status.estado === 'MORTO') return false;
  return true;
}

/**
 * Cura/reversão do efeito.
 *
 * - `via: 'convencional'` (default): respeita o guard sem_cura. Se sem_cura=true
 *   e ATIVO → no-op (retorna status inalterado, NÃO lança).
 * - `via: 'reversao'`: sempre passa (é a exceção da spec). Cancela o efeito.
 * - Após MORTO: nunca cura (não revive).
 * - Após CURADO: idempotente.
 */
export function curarTorcer(
  status: TorcerStatus,
  via: ViaCura = 'convencional'
): TorcerStatus {
  if (status.estado !== 'ATIVO') return status;

  // Guard sem_cura: cura convencional bloqueada enquanto Torcer ATIVO.
  if (via === 'convencional' && status.efeito_original.sem_cura === true) {
    return status;
  }

  return {
    ...status,
    estado: 'CURADO',
    turnos_sem_atacar_restantes: 0,
    rodadas_ate_morte_restantes: 0,
    sangramento_ativo: false,
  };
}

/** O alvo pode atacar? Silenciado enquanto ATIVO e com turnos restantes. */
export function alvoPodeAtacar(status: TorcerStatus | null): boolean {
  if (!status) return true;
  if (status.estado === 'MORTO') return false;
  if (status.estado === 'CURADO') return true;
  return status.turnos_sem_atacar_restantes <= 0;
}

/** Verifica se o alvo morreu pelo efeito. */
export function alvoEstaMorto(status: TorcerStatus | null): boolean {
  if (!status) return false;
  return status.estado === 'MORTO';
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