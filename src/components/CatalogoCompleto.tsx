import React, { useMemo } from 'react';
import { getTodasFichas } from '../data/loader';
import { buildCartasDistribuiveis } from '../engine/deckBuilder';
import type { Carta } from '../engine/deck';

const card: React.CSSProperties = {
  border: '1px solid #00a8ff',
  borderRadius: 10,
  padding: 14,
  background: 'linear-gradient(145deg,#050507,#111118)',
  boxShadow: '0 0 14px rgba(0,168,255,.18)',
};

function tipoLabel(tipo: Carta['tipo']): string {
  return tipo.replaceAll('_', ' ').toUpperCase();
}

export function CatalogoCompleto(): React.ReactElement {
  const fichas = useMemo(() => getTodasFichas(), []);
  const cartas = useMemo(() => buildCartasDistribuiveis(), []);
  const porTipo = useMemo(() => {
    const out = new Map<Carta['tipo'], Carta[]>();
    for (const carta of cartas) {
      const grupo = out.get(carta.tipo) ?? [];
      grupo.push(carta);
      out.set(carta.tipo, grupo);
    }
    return out;
  }, [cartas]);

  return (
    <div style={{ display: 'grid', gap: 16, padding: 16, color: '#eee', background: '#050507', minHeight: '100%' }}>
      <section style={card}>
        <h2 style={{ marginTop: 0, color: '#00a8ff' }}>Catálogo completo</h2>
        <p style={{ color: '#bbb', lineHeight: 1.5 }}>
          Lista de decks, cartas distribuíveis, técnicas inatas e habilidades definidas no projeto.
          Cartas exclusivas não entram nos decks compartilhados.
        </p>
      </section>

      <section style={card}>
        <h3 style={{ color: '#00a8ff' }}>Movimentos e ações</h3>
        <ul style={{ lineHeight: 1.7, color: '#ddd' }}>
          <li><strong>Movimentar:</strong> move uma casa adjacente por ação.</li>
          <li><strong>Atacar corpo a corpo:</strong> requer alvo adjacente e Energia Amaldiçoada ligada.</li>
          <li><strong>Ativar barreira:</strong> requer solicitação do jogador e EA ligada.</li>
          <li><strong>Usar carta ou skill:</strong> depende do custo EA, alcance e regra da carta.</li>
          <li><strong>Trocar EA:</strong> liga/desliga a Energia Amaldiçoada do feiticeiro ativo.</li>
          <li><strong>Excluir carta:</strong> remove uma carta da mão e envia para o descarte.</li>
          <li><strong>Limite de movimentos:</strong> até 3 ações por turno.</li>
        </ul>
      </section>

      <section style={card}>
        <h3 style={{ color: '#00a8ff' }}>Feiticeiros e habilidades</h3>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(260px,1fr))', gap: 12 }}>
          {fichas.map((ficha) => (
            <article key={ficha.id} style={{ ...card, boxShadow: 'none' }}>
              <h4 style={{ marginTop: 0 }}>{ficha.name}</h4>
              <div style={{ color: '#bbb', fontSize: 12, marginBottom: 8 }}>{ficha.schema_slots['12_nivel_luta']}</div>
              {ficha.skills.map((skill) => (
                <div key={skill.id} style={{ borderTop: '1px solid #333', padding: '8px 0' }}>
                  <strong>{skill.nome}</strong>
                  <div style={{ color: '#bbb', fontSize: 12, marginTop: 3 }}>{skill.descricao}</div>
                </div>
              ))}
            </article>
          ))}
        </div>
      </section>

      {[...porTipo.entries()].map(([tipo, cartasTipo]) => (
        <section key={tipo} style={card}>
          <h3 style={{ color: '#00a8ff' }}>{tipoLabel(tipo)} ({cartasTipo.length})</h3>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(220px,1fr))', gap: 10 }}>
            {cartasTipo.map((carta) => (
              <article key={carta.id} style={{ border: '1px solid #333', borderRadius: 8, padding: 10, background: '#111' }}>
                <strong>{carta.nome}</strong>
                <div style={{ color: '#888', fontSize: 11, marginTop: 4 }}>{carta.id}</div>
                <div style={{ color: '#bbb', fontSize: 12, marginTop: 6 }}>
                  EA: {String(carta.efeito.custo_ea ?? 0)} · Alcance: {String(carta.efeito.alcance ?? 'conforme efeito')}
                </div>
                {carta.efeito.efeito_adicional != null && (
                  <div style={{ color: '#bbb', fontSize: 12, marginTop: 4 }}>
                    {typeof carta.efeito.efeito_adicional === 'object'
                      ? JSON.stringify(carta.efeito.efeito_adicional)
                      : String(carta.efeito.efeito_adicional)}
                  </div>
                )}
              </article>
            ))}
          </div>
        </section>
      ))}
    </div>
  );
}

export default CatalogoCompleto;
