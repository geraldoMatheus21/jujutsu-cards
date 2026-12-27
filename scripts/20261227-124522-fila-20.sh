#!/usr/bin/env bash
# 20 — cria src/components/ModalFimPartida.tsx
set -euo pipefail

echo "==> 20/20: src/components/ModalFimPartida.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/ModalFimPartida.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
import React from 'react';
import type { IdJogador, PartidaConfig } from '../types/game';
import type { PartidaTatica } from '../engine/integradorTatico';
import { exportarReplay, baixarReplay, filenameReplay, type AcaoRegistrada } from '../engine/replayExport';

export interface ModalFimPartidaProps {
  aberto: boolean;
  partida: PartidaTatica;
  config: PartidaConfig;
  acoes?: AcaoRegistrada[];
  onReiniciar?: () => void;
  onVoltar?: () => void;
  onFechar?: () => void;
}

const nV = (p: PartidaTatica, v: IdJogador | null): string => {
  if (!v) return 'Empate / sem vencedor';
  return p.jogadores[v]?.ficha?.name ?? v;
};

const pB = (): boolean =>
  typeof document !== 'undefined' && typeof URL !== 'undefined';

export function ModalFimPartida({
  aberto, partida, config, acoes, onReiniciar, onVoltar, onFechar,
}: ModalFimPartidaProps): React.ReactElement | null {
  if (!aberto) return null;
  const pode = pB();
  const nv = nV(partida, partida.vencedor);
  const exp = () => {
    if (!pode) return;
    const p = exportarReplay(partida, config, { acoes });
    baixarReplay(p, filenameReplay(p));
  };
  const ov: React.CSSProperties = {
    position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.85)',
    display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 1200,
  };
  const mo: React.CSSProperties = {
    background: '#1a1a1a', color: '#eee', border: '1px solid #555',
    borderRadius: 8, padding: 20, maxWidth: 460, width: '92%',
    fontFamily: 'monospace', boxShadow: '0 8px 32px rgba(0,0,0,0.8)',
  };
  const sr: React.CSSProperties = {
    display: 'flex', justifyContent: 'space-between', fontSize: 12,
    color: '#bbb', padding: '4px 0', borderBottom: '1px solid #333',
  };
  const bb: React.CSSProperties = {
    padding: '8px 14px', border: 'none', borderRadius: 4, cursor: 'pointer',
    fontSize: 12, fontWeight: 'bold', width: '100%', marginTop: 6,
  };
  const bp: React.CSSProperties = { ...bb, background: '#1e88e5', color: '#fff' };
  const bs: React.CSSProperties = { ...bb, background: 'transparent', color: '#eee', border: '1px solid #666' };
  const bd: React.CSSProperties = { ...bp, background: '#444', color: '#888', cursor: 'not-allowed', opacity: 0.6 };

  return (
    <div style={ov} role="dialog" aria-modal="true">
      <div style={mo}>
        <div style={{
          fontSize: 18, fontWeight: 'bold', textAlign: 'center',
          marginBottom: 8, color: partida.vencedor ? '#4caf50' : '#ffb300',
        }}>
          {partida.vencedor ? `🏆 ${nv} venceu!` : '⚔️ Partida encerrada'}
        </div>
        <div style={{ marginTop: 12, marginBottom: 12 }}>
          <div style={sr}><span>Turno final</span><span>{partida.turno_atual}</span></div>
          <div style={sr}><span>Entradas de log</span><span>{partida.log_combate.length}</span></div>
          <div style={sr}><span>Partida</span><span style={{ fontSize: 10 }}>{partida.id_partida}</span></div>
        </div>
        <button type="button" onClick={exp} disabled={!pode} style={pode ? bp : bd} title={pode ? 'Baixa JSON' : 'Indisponível'}>Exportar Replay (JSON)</button>
        {onReiniciar && <button type="button" onClick={onReiniciar} style={bp}>Jogar Novamente</button>}
        {onVoltar && <button type="button" onClick={onVoltar} style={bs}>Voltar ao Menu</button>}
        {onFechar && <button type="button" onClick={onFechar} style={{ ...bs, border: 'none', marginTop: 12, color: '#888', fontSize: 11 }}>Fechar</button>}
      </div>
    </div>
  );
}

export default ModalFimPartida;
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