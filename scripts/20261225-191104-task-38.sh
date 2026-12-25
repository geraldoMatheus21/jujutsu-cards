#!/usr/bin/env bash
# task-38-write.sh — cria src/App.tsx
set -euo pipefail

echo "==> task-38-write: App.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/App.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Shell da aplicação — Jujutsu Cards (task 38).
 *
 * 3 abas:
 *   - Ficha & Card        — CardPersonagem (task 12) + seletor de personagem
 *   - Tabela & Probabilidade — TabelaProbabilidade (task 13)
 *   - Arena / Mesa de Teste — placeholder até task 39/40
 *
 * Navegação por abas via useState (sem react-router).
 * Estado preservado: as 3 seções ficam MONTADAS, apenas ocultas com
 * `display: none` — assim o foguinho do CardPersonagem e os selects da
 * Tabela sobrevivem à troca de aba.
 *
 * Personagem selecionado força remount do CardPersonagem via `key` —
 * evita herdar estado do foguinho do personagem anterior.
 *
 * `validarTudo()` roda no boot (useEffect) e mostra banner âmbar se
 * houver erro de integridade no loader. Nada trava a app.
 */

import { useEffect, useState } from 'react';
import type { CSSProperties } from 'react';
import CardPersonagem from './components/CardPersonagem';
import TabelaProbabilidade from './components/TabelaProbabilidade';
import { getTodasFichas, validarTudo } from './data/loader';
import type { PersonagemBase } from './types/game';

// ============================================================
// Constantes
// ============================================================

type Aba = 'ficha' | 'tabela' | 'arena';

const ABAS: ReadonlyArray<{ id: Aba; label: string }> = [
  { id: 'ficha', label: 'Ficha & Card' },
  { id: 'tabela', label: 'Tabela & Probabilidade' },
  { id: 'arena', label: 'Arena / Mesa de Teste' },
];

const C = {
  bg: '#0f0f17',
  bg2: '#16161f',
  bg3: '#1e1e2c',
  border: '#2a2a3a',
  text: '#e8e8f0',
  textDim: '#8a8a9a',
  accent: '#7c3aed',
  accent2: '#f59e0b',
  cyan: '#22d3ee',
  red: '#ef4444',
} as const;

// ============================================================
// Estilos (inline — sem dependência de lib)
// ============================================================

const S: Record<string, CSSProperties> = {
  app: {
    minHeight: '100vh',
    background: C.bg,
    color: C.text,
    fontFamily:
      'system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif',
    padding: 0,
    margin: 0,
  },
  header: {
    background: C.bg2,
    borderBottom: `1px solid ${C.border}`,
    padding: '1rem 1.5rem',
    display: 'flex',
    alignItems: 'baseline',
    gap: '1rem',
    flexWrap: 'wrap',
  },
  titulo: {
    margin: 0,
    fontSize: '1.5rem',
    fontWeight: 800,
    letterSpacing: '-0.02em',
    background: `linear-gradient(90deg, ${C.accent}, ${C.accent2})`,
    WebkitBackgroundClip: 'text',
    WebkitTextFillColor: 'transparent',
    backgroundClip: 'text',
  },
  subtitulo: {
    fontSize: '0.85rem',
    color: C.textDim,
  },
  bannerErro: {
    background: 'rgba(245, 158, 11, 0.15)',
    borderBottom: `1px solid ${C.accent2}`,
    color: C.accent2,
    padding: '0.5rem 1.5rem',
    fontSize: '0.85rem',
  },
  nav: {
    background: C.bg2,
    borderBottom: `1px solid ${C.border}`,
    padding: '0 1.5rem',
    display: 'flex',
    gap: 0,
    overflowX: 'auto',
  },
  botaoAba: {
    background: 'transparent',
    color: C.textDim,
    border: 'none',
    borderBottom: '2px solid transparent',
    padding: '0.75rem 1.25rem',
    cursor: 'pointer',
    fontSize: '0.9rem',
    fontWeight: 600,
    whiteSpace: 'nowrap',
    transition: 'color 0.15s, border-color 0.15s',
  },
  botaoAbaAtivo: {
    color: C.text,
    borderBottomColor: C.accent,
  },
  main: {
    padding: '1.5rem',
    maxWidth: 1400,
    margin: '0 auto',
  },
  barraSelecao: {
    marginBottom: '1rem',
    display: 'flex',
    alignItems: 'center',
    gap: '0.75rem',
    flexWrap: 'wrap',
  },
  label: {
    display: 'flex',
    alignItems: 'center',
    gap: '0.5rem',
    fontSize: '0.9rem',
    color: C.textDim,
  },
  select: {
    background: C.bg3,
    color: C.text,
    border: `1px solid ${C.border}`,
    borderRadius: 6,
    padding: '0.4rem 0.75rem',
    fontSize: '0.9rem',
    cursor: 'pointer',
  },
  placeholder: {
    background: C.bg2,
    border: `1px dashed ${C.border}`,
    borderRadius: 12,
    padding: '2rem',
    textAlign: 'center',
    color: C.textDim,
  },
  placeholderTitulo: {
    margin: '0 0 0.5rem 0',
    color: C.text,
    fontSize: '1.25rem',
  },
};

// ============================================================
// Componente
// ============================================================

export default function App() {
  const [abaAtiva, setAbaAtiva] = useState<Aba>('ficha');
  const [fichaId, setFichaId] = useState<string>('');
  const [bootErros, setBootErros] = useState<string[]>([]);
  const [fichas, setFichas] = useState<PersonagemBase[]>([]);

  // Boot: valida integridade + carrega fichas
  useEffect(() => {
    const { ok, erros } = validarTudo();
    if (!ok) {
      console.warn('[loader] erros de integridade:', erros);
      setBootErros(erros);
    }

    try {
      const todas = getTodasFichas();
      setFichas(todas);
      if (todas.length > 0 && !fichaId) {
        setFichaId(todas[0].id);
      }
    } catch (e) {
      const msg = e instanceof Error ? e.message : String(e);
      console.warn('[loader] falha ao carregar fichas:', msg);
      setBootErros((prev) => [...prev, msg]);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const fichaSelecionada = fichas.find((f) => f.id === fichaId) ?? fichas[0] ?? null;

  return (
    <div style={S.app}>
      <header style={S.header}>
        <h1 style={S.titulo}>Jujutsu Cards</h1>
        <span style={S.subtitulo}>A Morte do Feto Amaldiçoado — RPG de Cartas</span>
      </header>

      {bootErros.length > 0 && (
        <div style={S.bannerErro}>
          ⚠ {bootErros.length} erro(s) de integridade no loader — ver console.
          {' '}
          <details style={{ display: 'inline' }}>
            <summary style={{ cursor: 'pointer', display: 'inline' }}>ver</summary>
            <ul style={{ margin: '0.5rem 0 0 1.5rem', padding: 0 }}>
              {bootErros.map((e, i) => (
                <li key={i} style={{ fontSize: '0.8rem' }}>{e}</li>
              ))}
            </ul>
          </details>
        </div>
      )}

      <nav style={S.nav}>
        {ABAS.map((aba) => (
          <button
            key={aba.id}
            type="button"
            onClick={() => setAbaAtiva(aba.id)}
            style={{
              ...S.botaoAba,
              ...(abaAtiva === aba.id ? S.botaoAbaAtivo : {}),
            }}
          >
            {aba.label}
          </button>
        ))}
      </nav>

      <main style={S.main}>
        {/* Aba 1 — Ficha & Card */}
        <section style={{ display: abaAtiva === 'ficha' ? 'block' : 'none' }}>
          {fichas.length > 0 ? (
            <>
              <div style={S.barraSelecao}>
                <label style={S.label}>
                  Personagem:
                  <select
                    value={fichaSelecionada?.id ?? ''}
                    onChange={(e) => setFichaId(e.target.value)}
                    style={S.select}
                  >
                    {fichas.map((f) => (
                      <option key={f.id} value={f.id}>
                        {f.name} — {f.schema_slots['1_grau']}
                      </option>
                    ))}
                  </select>
                </label>
              </div>

              {fichaSelecionada && (
                <CardPersonagem
                  key={fichaSelecionada.id}
                  personagem={fichaSelecionada as unknown as React.ComponentProps<
                    typeof CardPersonagem
                  >['personagem']}
                />
              )}
            </>
          ) : (
            <div style={S.placeholder}>
              <p style={S.placeholderTitulo}>Sem fichas carregadas</p>
              <p>Verifique os erros do loader acima ou o console.</p>
            </div>
          )}
        </section>

        {/* Aba 2 — Tabela & Probabilidade */}
        <section style={{ display: abaAtiva === 'tabela' ? 'block' : 'none' }}>
          <TabelaProbabilidade />
        </section>

        {/* Aba 3 — Arena (placeholder até task 39/40) */}
        <section style={{ display: abaAtiva === 'arena' ? 'block' : 'none' }}>
          <div style={S.placeholder}>
            <p style={S.placeholderTitulo}>Arena de Combate 1v1</p>
            <p>
              Em construção — chega com a <strong>task 39</strong> (Painel do
              Jogador) e <strong>task 40</strong> (Arena de Combate).
            </p>
            <p style={{ fontSize: '0.85rem', marginTop: '1rem' }}>
              O motor já está pronto: <code>engine/partida.ts</code>{' '}
              (<code>inicializarPartida</code>, <code>executarAcaoPartida</code>,{' '}
              <code>avancarPartida</code>) — falta a camada visual.
            </p>
          </div>
        </section>
      </main>
    </div>
  );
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