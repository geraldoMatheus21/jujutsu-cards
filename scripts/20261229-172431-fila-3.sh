#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/reacaoRules.ts" <<'PY'
import sys,os
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
s=r'''import rulesGlobal from '../../data/config/rules-global.json';
import type { CartaReacao, EfeitoReacao, GatilhoReacao } from './reacao';

interface EfeitoImediato {
  tipo?: string;
  percentual?: number;
  percentual_dano_recebido?: number;
  valor_maximo?: number;
}

interface CartaReacaoRules {
  id: string;
  nome: string;
  gatilho_ativacao: string;
  custo_ea: number;
  efeito_imediato?: EfeitoImediato;
}

function mapearEfeito(e: EfeitoImediato | undefined): { efeito: EfeitoReacao; reducao_pct?: number; reducao_fixa?: number; contra_pct?: number } | null {
  const t = e?.tipo;
  if (t === 'anula_ataque' || t === 'esquiva_com_movimento') return { efeito: 'esquiva' };
  if (t === 'reducao_percentual_dano') return { efeito: 'reducao', reducao_pct: e?.percentual ?? 0 };
  if (t === 'absorcao') return { efeito: 'reducao', reducao_fixa: e?.valor_maximo ?? 0 };
  if (t === 'contra_ataque') return { efeito: 'contra-golpe', contra_pct: e?.percentual_dano_recebido ?? 0 };
  return null;
}

export function cartasReacaoDoRules(): CartaReacao[] {
  const raw = (rulesGlobal as unknown as { cartas?: { tipos?: { reacao?: { cartas?: CartaReacaoRules[] } } } }).cartas?.tipos?.reacao?.cartas ?? [];
  const out: CartaReacao[] = [];
  for (const c of raw) {
    const m = mapearEfeito(c.efeito_imediato);
    if (!m) continue;
    out.push({ id: c.id, nome: c.nome, gatilhos: [c.gatilho_ativacao as GatilhoReacao], custo_ea: c.custo_ea, ...m });
  }
  return out;
}
'''
open(p,'w',encoding='utf-8').write(s)
print('OK:',p)
PY