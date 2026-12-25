#!/usr/bin/env bash
# task-13-write.sh — cria src/components/TabelaProbabilidade.tsx
set -euo pipefail

echo "==> task-13-write: components/TabelaProbabilidade.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/TabelaProbabilidade.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Página 2 — Tabela & Probabilidade (Jujutsu Cards).
 *
 * Spec §2.2:
 *   - Tabela de referência por Grau (3º, 2º, 1º, Especial)
 *   - Rolagens de dado por nível (dado nível Especial no Gojo = d20)
 *   - Conversões de probabilidade
 *
 * Layout:
 *   Seção 1 — Tabela: graus × stats (faixas + multiplicador de switch).
 *   Seção 2 — Rolagem: escolhe grau + stat, rola o dado do grau,
 *             converte a face linearmente para dentro da faixa.
 *   Seção 3 — Probabilidade: para cada face do dado, mostra a
 *             probabilidade uniforme (1/N) e o valor convertido.
 *
 * Assunções (documentadas, não travam):
 *   - Dado por grau: 3º d6, 2º d8, 1º d10, Especial d20.
 *     Edite DADO_POR_GRAU se quiser outro mapeamento.
 *   - Conversão linear: face 1 → min, face N → max, uniforme no meio.
 *   - Probabilidade é uniforme (dado justo).
 */

import { useMemo, useState } from 'react';
import type { CSSProperties } from 'react';
import rulesGlobal from '../../data/config/rules-global.json';

export type Grau = '3º Grau' | '2º Grau' | '1º Grau' | 'Especial';

export const GRAUS: readonly Grau[] = ['3º Grau', '2º Grau', '1º Grau', 'Especial'];

/** Faces do dado por grau. Editável. */
export const DADO_POR_GRAU: Record<Grau, number> = {
  '3º Grau': 6,
  '2º Grau': 8,
  '1º Grau': 10,
  'Especial': 20,
};

export interface GrauTabela {
  pv_base: [number, number];
  ea_base: [number, number];
  def_base: [number, number];
  atk_base: [number, number];
  switch_ea_mult: number;
}

type StatKey = 'pv_base' | 'ea_base' | 'def_base' | 'atk_base';

function lerTabelaGraus(): Partial<Record<Grau, GrauTabela>> {
  return ((rulesGlobal as any).tabelas?.graus ?? {}) as Partial<Record<Grau, GrauTabela>>;
}

/** Mapeia face (1..faces) para valor dentro de [min, max] linearmente. */
export function converterFaceParaStat(face: number, faces: number, faixa: [number, number]): number {
  if (faces <= 1) return faixa[0];
  const [min, max] = faixa;
  const t = (face - 1) / (faces - 1);
  return Math.round((min + t * (max - min)) * 100) / 100;
}

/** Rola um dN e devolve 1..N. */
export function rolarDado(faces: number): number {
  return Math.floor(Math.random() * faces) + 1;
}

export interface RolagemResultado {
  grau: Grau;
  faces: number;
  face: number;
  stat: StatKey;
  valor: number;
}

export interface TabelaProbabilidadeProps {
  /** Stat a converter na rolagem. Default: 'pv_base'. */
  statPadrao?: StatKey;
}

export function TabelaProbabilidade({ statPadrao = 'pv_base' }: TabelaProbabilidadeProps) {
  const tabela = useMemo(lerTabelaGraus, []);
  const [grauSel, setGrauSel] = useState<Grau>('1º Grau');
  const [statSel, setStatSel] = useState<StatKey>(statPadrao);
  const [ultima, setUltima] = useState<RolagemResultado | null>(null);

  const faces = DADO_POR_GRAU[grauSel];
  const faixa: [number, number] = tabela[grauSel]?.[statSel] ?? [0, 0];

  function rolar() {
    const face = rolarDado(faces);
    const valor = converterFaceParaStat(face, faces, faixa);
    setUltima({ grau: grauSel, faces, face, stat: statSel, valor });
  }

  return (
    <div style={{ fontFamily: 'sans-serif', padding: '1rem', maxWidth: 960 }}>
      <h2 style={{ marginTop: 0 }}>Tabela &amp; Probabilidade</h2>

      {/* Seção 1 — tabela de referência */}
      <section style={{ marginBottom: '1.5rem' }}>
        <h3 style={{ fontSize: '1rem' }}>Tabela de referência por Grau</h3>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
          <thead>
            <tr style={{ background: 'rgba(0,0,0,0.06)' }}>
              <th style={th}>Grau</th>
              <th style={th}>PV base</th>
              <th style={th}>EA base</th>
              <th style={th}>DEF base</th>
              <th style={th}>ATK base</th>
              <th style={th}>Switch EA</th>
            </tr>
          </thead>
          <tbody>
            {GRAUS.map((g) => {
              const t = tabela[g];
              if (!t) return null;
              return (
                <tr
                  key={g}
                  style={{
                    background: g === grauSel ? 'rgba(0,0,0,0.03)' : 'transparent',
                  }}
                >
                  <td style={td}>{g}</td>
                  <td style={td}>{fmtFaixa(t.pv_base)}</td>
                  <td style={td}>{fmtFaixa(t.ea_base)}</td>
                  <td style={td}>{fmtFaixa(t.def_base)}</td>
                  <td style={td}>{fmtFaixa(t.atk_base)}</td>
                  <td style={td}>{Math.round(t.switch_ea_mult * 100)}%</td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </section>

      {/* Seção 2 — rolagem */}
      <section style={{ marginBottom: '1.5rem' }}>
        <h3 style={{ fontSize: '1rem' }}>Rolagem por Grau</h3>
        <div
          style={{
            display: 'flex',
            gap: '0.5rem',
            flexWrap: 'wrap',
            marginBottom: '0.75rem',
            alignItems: 'center',
          }}
        >
          <label style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: '0.85rem' }}>
            Grau:
            <select
              value={grauSel}
              onChange={(e) => {
                setGrauSel(e.target.value as Grau);
                setUltima(null);
              }}
              style={select}
            >
              {GRAUS.map((g) => (
                <option key={g} value={g}>
                  {g}
                </option>
              ))}
            </select>
          </label>
          <label style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: '0.85rem' }}>
            Stat:
            <select
              value={statSel}
              onChange={(e) => {
                setStatSel(e.target.value as StatKey);
                setUltima(null);
              }}
              style={select}
            >
              <option value="pv_base">PV</option>
              <option value="ea_base">EA</option>
              <option value="def_base">DEF</option>
              <option value="atk_base">ATK</option>
            </select>
          </label>
          <button
            type="button"
            onClick={rolar}
            style={{
              background: '#111',
              color: '#fff',
              border: 'none',
              borderRadius: 8,
              padding: '0.4rem 1rem',
              cursor: 'pointer',
              fontWeight: 600,
            }}
          >
            Rolar d{faces}
          </button>
        </div>
        {ultima && (
          <div
            style={{
              background: 'rgba(0,0,0,0.06)',
              borderRadius: 8,
              padding: '0.75rem 1rem',
              fontSize: '0.9rem',
            }}
          >
            <strong>{ultima.grau}</strong> · d{ultima.faces} → face{' '}
            <strong>{ultima.face}</strong> · {ultima.stat} ={' '}
            <strong>{ultima.valor}</strong> (faixa {fmtFaixa(faixa)})
          </div>
        )}
      </section>

      {/* Seção 3 — probabilidade */}
      <section>
        <h3 style={{ fontSize: '1rem' }}>
          Probabilidade — d{faces} no grau {grauSel}
        </h3>
        <p style={{ fontSize: '0.8rem', opacity: 0.75, marginTop: 0 }}>
          Cada face tem probabilidade <strong>{fmtProb(1 / faces)}</strong>. Faixa de{' '}
          {statSel}: {fmtFaixa(faixa)}.
        </p>
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: `repeat(${Math.min(faces, 10)}, 1fr)`,
            gap: 4,
          }}
        >
          {Array.from({ length: faces }, (_, i) => i + 1).map((face) => {
            const valor = converterFaceParaStat(face, faces, faixa);
            return (
              <div
                key={face}
                style={{
                  background: 'rgba(0,0,0,0.04)',
                  borderRadius: 6,
                  padding: '0.3rem 0.4rem',
                  fontSize: '0.7rem',
                  textAlign: 'center',
                }}
              >
                <div style={{ fontWeight: 700 }}>{face}</div>
                <div style={{ opacity: 0.7 }}>{valor}</div>
                <div style={{ opacity: 0.5 }}>{fmtProb(1 / faces)}</div>
              </div>
            );
          })}
        </div>
      </section>
    </div>
  );
}

function fmtFaixa(f: [number, number]): string {
  return `${f[0]} – ${f[1]}`;
}

function fmtProb(p: number): string {
  return `${Math.round(p * 10000) / 100}%`;
}

const th: CSSProperties = {
  textAlign: 'left',
  padding: '0.5rem',
  borderBottom: '1px solid #ccc',
  fontWeight: 600,
};
const td: CSSProperties = {
  padding: '0.4rem 0.5rem',
  borderBottom: '1px solid #eee',
};
const select: CSSProperties = {
  borderRadius: 6,
  border: '1px solid #ccc',
  padding: '0.3rem 0.5rem',
  fontSize: '0.85rem',
};

export default TabelaProbabilidade;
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