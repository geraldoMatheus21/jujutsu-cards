/**
 * Shell da aplicação — Jujutsu Cards (task 38).
 *
 * 3 abas: Ficha & Card / Tabela & Probabilidade / Arena (placeholder).
 * Navegação via useState (sem router). Seções montadas com display:none
 * pra preservar estado interno (foguinho, selects).
 */

import { useEffect, useMemo, useState } from 'react';
import type { CSSProperties, ComponentProps, ChangeEvent } from 'react';
import CardPersonagem from './components/CardPersonagem';
import TabelaProbabilidade from './components/TabelaProbabilidade';
import CatalogoCompleto from './components/CatalogoCompleto';
import { ArenaCombateTatico } from './components/ArenaCombateTatico';
import { inicializarPartida } from './engine/partida';
import { resolverAcao } from './engine/acao';
import { getTodasFichas, validarTudo, getShikigamisSeed } from './data/loader';
import { decksDisponiveis, sortearDeck } from './engine/deckOptions';
import { validarReplay, type ReplayPayload } from './engine/replayExport';
import type { ShikigamiSeed } from './engine/shikigami';
import type { PersonagemBase } from './types/game';

type Aba = 'ficha' | 'tabela' | 'catalogo' | 'arena';

const ABAS: ReadonlyArray<{ id: Aba; label: string }> = [
  { id: 'ficha', label: 'Ficha & Card' },
  { id: 'tabela', label: 'Tabela & Probabilidade' },
  { id: 'catalogo', label: 'Catálogo Completo' },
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
} as const;

const S: Record<string, CSSProperties> = {
  app: {
    minHeight: '100vh',
    background: C.bg,
    color: C.text,
    fontFamily:
      'system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif',
    margin: 0,
    padding: 0,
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
  subtitulo: { fontSize: '0.85rem', color: C.textDim },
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
  },
  botaoAbaAtivo: { color: C.text, borderBottomColor: C.accent },
  main: { padding: '1.5rem', maxWidth: 1400, margin: '0 auto' },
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

export default function App() {
  const [abaAtiva, setAbaAtiva] = useState<Aba>('ficha');
  const [cargaInicial] = useState(() => {
    const erros: string[] = [];
    const validacao = validarTudo();
    if (!validacao.ok) erros.push(...validacao.erros);
    try {
      const todas = getTodasFichas();
      return { fichas: todas, erros };
    } catch (error) {
      erros.push(error instanceof Error ? error.message : String(error));
      return { fichas: [] as PersonagemBase[], erros };
    }
  });
  const fichas = cargaInicial.fichas;
  const bootErrosCarregamento = cargaInicial.erros;
  const [fichaId, setFichaId] = useState<string>(() => cargaInicial.fichas[0]?.id ?? '');
  const [bootErros, setBootErros] = useState<string[]>([]);
  const [replayPayload, setReplayPayload] = useState<ReplayPayload | null>(null);
  const [started, setStarted] = useState(false);
  const [modoJogo] = useState<'cpu'>('cpu');
  const [nivelJogo, setNivelJogo] = useState('2º Grau');
  const [fichaP1Id, setFichaP1Id] = useState(() => cargaInicial.fichas[0]?.id ?? '');
  const [fichaP2Id, setFichaP2Id] = useState(
    () => cargaInicial.fichas.find((f) => f.id !== cargaInicial.fichas[0]?.id)?.id ?? cargaInicial.fichas[0]?.id ?? ''
  );
  const [ferramentaP1Id, setFerramentaP1Id] = useState('');
  const errosExibidos = [...bootErrosCarregamento, ...bootErros];
  const lerReplay = (e: ChangeEvent<HTMLInputElement>) => {
    const f = e.target.files?.[0];
    if (!f) return;
    f.text().then((t: string) => {
      try {
        const o: unknown = JSON.parse(t);
        const v = validarReplay(o);
        if (!v.ok) {
          setBootErros((p) => [...p, 'replay: ' + v.erros.join(', ')]);
          return;
        }
        setReplayPayload(o as ReplayPayload);
      } catch {
        setBootErros((p) => [...p, 'replay: json invalido']);
      }
    });
  };
  const partidaInicial = useMemo(
    () => (fichas.length >= 2 ? (() => {
      const deckTodas = sortearDeck();
      const ferramentaP1 = deckTodas.cartas.find((c) => c.id === ferramentaP1Id) ?? null;
      const jogadorP1 = fichas.find((f) => f.id === fichaP1Id) ?? fichas[0];
      const jogadorP2 = fichas.find((f) => f.id === fichaP2Id) ?? fichas.find((f) => f.id !== jogadorP1.id) ?? fichas[1];
      return inicializarPartida({ id_partida: 'local', ficha_p1: jogadorP1, ficha_p2: jogadorP2, deck_p1: deckTodas.cartas, deck_p2: deckTodas.cartas, ferramenta_p1: ferramentaP1, ferramenta_p2: null });
    })() : null),
    [fichas, fichaP1Id, fichaP2Id, ferramentaP1Id]
  );

  const seeds = useMemo(() => {
    const out: Record<string, ShikigamiSeed> = {};
    for (const t of getShikigamisSeed().tokens) out[t.id] = t;
    return out;
  }, []);

  useEffect(() => {
    if (bootErrosCarregamento.length > 0) {
      console.warn('[loader] erros de integridade:', bootErrosCarregamento);
    }
  }, [bootErrosCarregamento]);

const deps = useMemo(() => ({ resolverAcao }), []);

  const fichaSelecionada =
    fichas.find((f) => f.id === fichaId) ?? fichas[0] ?? null;

  return (
    <div style={S.app}>
      <header style={S.header}>
        <h1 style={S.titulo}>Jujutsu Cards</h1>
        <span style={S.subtitulo}>
          A Morte do Feto Amaldiçoado — RPG de Cartas
        </span>
      </header>

      {errosExibidos.length > 0 && (
        <div style={S.bannerErro}>
          ⚠ {errosExibidos.length} erro(s) de integridade no loader — ver console.{' '}
          <details style={{ display: 'inline' }}>
            <summary style={{ cursor: 'pointer', display: 'inline' }}>ver</summary>
            <ul style={{ margin: '0.5rem 0 0 1.5rem', padding: 0 }}>
              {errosExibidos.map((e, i) => (
                <li key={i} style={{ fontSize: '0.8rem' }}>
                  {e}
                </li>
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
                  personagem={
                    fichaSelecionada as unknown as ComponentProps<
                      typeof CardPersonagem
                    >['personagem']
                  }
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

        <section style={{ display: abaAtiva === 'tabela' ? 'block' : 'none' }}>
          <TabelaProbabilidade />
        </section>

        <section style={{ display: abaAtiva === 'catalogo' ? 'block' : 'none' }}>
          <CatalogoCompleto />
        </section>

                <section style={{ display: abaAtiva === 'arena' ? 'block' : 'none' }}>
                  {!partidaInicial ? (
                    <div style={S.placeholder}>
                      <p style={S.placeholderTitulo}>Arena de Combate 1v1</p>
                      <p>Carregue pelo menos 2 fichas para abrir a arena.</p>
                    </div>
                  ) : !started ? (
                    <div style={{ padding: 16, border: '1px solid #333', borderRadius: 8, marginBottom: 8 }}>
                      <h3>Escolha os feiticeiros e o deck</h3>
                      <label style={{ display: 'inline-block', marginRight: 12 }}>
                        Jogador 1{' '}
                        <select
                          value={fichaP1Id}
                          onChange={(e) => {
                            const id = e.target.value;
                            setFichaP1Id(id);
                            if (id === fichaP2Id) {
                              setFichaP2Id(fichas.find((f) => f.id !== id)?.id ?? id);
                            }
                          }}
                        >
                          {fichas.map((f) => <option key={f.id} value={f.id}>{f.name}</option>)}
                        </select>
                      </label>
                      <label style={{ display: 'inline-block', marginRight: 12 }}>
                        CPU{' '}
                        <select value={fichaP2Id} onChange={(e) => setFichaP2Id(e.target.value)}>
                          {fichas.filter((f) => f.id !== fichaP1Id).map((f) => (
                            <option key={f.id} value={f.id}>{f.name}</option>
                          ))}
                        </select>
                      </label>
                      <div style={{ display: 'inline-block', marginRight: 12, color: '#ffb300', fontWeight: 'bold' }}>
                        Deck: Todas as cartas não exclusivas
                      </div>
                      <label style={{ display: 'inline-block', marginRight: 12 }}>
                        Ferramenta do jogador{' '}
                        <select value={ferramentaP1Id} onChange={(e) => setFerramentaP1Id(e.target.value)}>
                          <option value="">Nenhuma</option>
                          {decksDisponiveis()[0].cartas.filter((c) => c.tipo === 'ferramenta').map((c) => (
                            <option key={c.id} value={c.id}>{c.nome}</option>
                          ))}
                        </select>
                      </label>
                      <fieldset style={{ display: 'inline-flex', alignItems: 'center', gap: 6, margin: '0 12px 0 0', padding: 6, border: '1px solid #333', borderRadius: 8 }}>
                        <legend style={{ color: '#bbb', fontSize: 11 }}>Nível do jogo</legend>
                        {[
                          { nome: '4º Grau', cor: '#9ca3af' },
                          { nome: '3º Grau', cor: '#cd7f32' },
                          { nome: '2º Grau', cor: '#c0c0c0' },
                          { nome: 'Semi-1º Grau', cor: '#22c55e' },
                          { nome: '1º Grau', cor: '#60a5fa' },
                          { nome: 'Especial', cor: '#a78bfa' },
                          { nome: 'Especial Calamidade', cor: '#ef4444' },
                        ].map((nivel) => (
                          <button
                            key={nivel.nome}
                            type="button"
                            onClick={() => setNivelJogo(nivel.nome)}
                            style={{
                              padding: '5px 8px',
                              border: `2px solid ${nivel.cor}`,
                              borderRadius: 999,
                              background: nivelJogo === nivel.nome ? nivel.cor : '#111',
                              color: nivelJogo === nivel.nome ? '#111' : nivel.cor,
                              cursor: 'pointer',
                              fontSize: 10,
                              fontWeight: 'bold',
                              boxShadow: nivelJogo === nivel.nome ? `0 0 10px ${nivel.cor}` : 'none',
                            }}
                          >
                            {nivel.nome}
                          </button>
                        ))}
                      </fieldset>
                      <button type="button" onClick={() => setStarted(true)}>Começar Partida</button>
                    </div>
                  ) : (
                    <>
                      <input type="file" accept=".json" onChange={lerReplay} style={{ marginBottom: 8 }} />
                      <ArenaCombateTatico
                        partida_inicial={partidaInicial}
                        modo_inicial={modoJogo}
                        nivel_jogo={nivelJogo}
                        seeds={seeds}
                        deps={deps}
                        replay_payload={replayPayload ?? undefined}
                      />
                    </>
                  )}
                </section>
      </main>
    </div>
  );
}
