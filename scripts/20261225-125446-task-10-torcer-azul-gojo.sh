#!/usr/bin/env bash
# task-10-write.sh — cria src/engine/torcer.ts
set -euo pipefail

echo "==> task-10-write: engine/torcer.ts"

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
 *   - morte após 3 rodadas se não houver cura/reversão (morte_apos_rodadas)
 *
 * Como 3 < 4, a morte chega antes do fim do silêncio (se não curado).
 * Ordem de eventos com os valores padrão:
 *   aplicado → 4/3 (silenciado)
 *     tick    → 3/2
 *     tick    → 2/1
 *     tick    → 1/0 → MORTO
 *
 * Cura/reversão: zera o efeito (estado = CURADO). A spec §6.5 é explícita
 * ("sem cura/reversão, morre após 3 rodadas"), então a cura previne a morte.
 * O flag `sem_cura=true` na skill do Gojo é descritivo (sem cura → morte),
 * não uma trava. Se quiser torná-lo trava real, descomente o guard em
 * `curarTorcer`.
 *
 * A engine não aplica dano aqui — o dano alto do Azul — Torcer é definido
 * na mesa e aplicado pelo módulo de mitigação (task 8). Este módulo cuida
 * apenas da contagem de turnos e do estado do alvo.
 */

export type TorcerEstado = 'ATIVO' | 'CURADO' | 'MORTO';

export interface TorcerEfeito {
  turnos_sem_atacar: number;
  morte_apos_rodadas: number;
  /** Flag da skill. Interpretação adotada: descritivo (sem cura → morte). */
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
}

export const TORCER_TURNOS_PADRAO = 4;
export const TORCER_RODADAS_MORTE_PADRAO = 3;

/** Aplica o efeito no alvo. Retorna o estado inicial ATIVO. */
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
  };
}

/**
 * Avança uma rodada no contador. Decrementa ambos os contadores.
 * Quando rodadas_ate_morte_restantes chega a 0, estado vira MORTO.
 * Não faz nada se o estado já for CURADO ou MORTO.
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
    };
  }
  return {
    ...status,
    turnos_sem_atacar_restantes: turnos,
    rodadas_ate_morte_restantes: rodadas,
  };
}

/**
 * Cura/reversão: cancela o efeito. Só funciona enquanto estado === 'ATIVO'.
 * Após MORTO, não revive. Após CURADO, é idempotente.
 */
export function curarTorcer(status: TorcerStatus): TorcerStatus {
  if (status.estado !== 'ATIVO') return status;

  // Interpretação adotada: cura previne a morte.
  // Se quiser que sem_cura=true seja trava real (alvo imune a cura), descomente:
  // if (status.efeito_original.sem_cura) {
  //   throw new Error('Azul — Torcer: efeito marcado sem_cura=true — alvo imune a cura');
  // }

  return {
    ...status,
    estado: 'CURADO',
    turnos_sem_atacar_restantes: 0,
    rodadas_ate_morte_restantes: 0,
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
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"