cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || { echo "FALTA tests $(pwd)"; ls -a; exit 1; }
cat > tests/sistemas-cadastro.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { hpMultBarreira, nativasDeBarreira, criarBarreiraV2, bloqueiaEa } from '../src/engine/barreiraV2';
import { custoEaDominio, podeExpandirDominio, criarDominio, efeitoAcertoGarantido, multBuffTerritorial, resolverDueloDominio } from '../src/engine/dominio';
import { iniciarDominioSimples, carregarDominioSimples, imunidadeDominioSimples, liberarSaque } from '../src/engine/dominioSimples';
import { amplificacaoNeutraliza } from '../src/engine/amplificacao';
import { DEZ_SOMBRAS, inventarioSombra, podeTotalidade } from '../src/engine/dezSombras';
import { dedoEstadoInicial, podeConsumirDedo, consumirDedo } from '../src/engine/dedoSukuna';

describe('sistemas do cadastro', () => {
  it('escala de HP da barreira', () => { expect(hpMultBarreira(1)).toBe(1); expect(hpMultBarreira(6)).toBe(5); });
  it('nativas de barreira por tecnica', () => { expect(nativasDeBarreira(4)).toContain('cortina'); expect(nativasDeBarreira(0)).toEqual([]); });
  it('cria barreira v2 com multiplicador', () => { expect(criarBarreiraV2('bloqueio_ea', 10, 6).hp_max).toBe(50); expect(bloqueiaEa(criarBarreiraV2('bloqueio_ea', 10, 2))).toBe(true); });
  it('dominio exige alma <= 50%', () => { expect(podeExpandirDominio(2, 100, 100, false).ok).toBe(true); expect(podeExpandirDominio(3, 100, 100, false).ok).toBe(false); });
  it('custo e arquétipos', () => { expect(custoEaDominio(100)).toBe(25); const d = criarDominio(1, ['p2'], 100); expect(efeitoAcertoGarantido(d, 'p2')).toBe(true); expect(multBuffTerritorial(criarDominio(2, [], 100))).toBe(1.5); expect(resolverDueloDominio(1, 1, 2, 1)).toBe('b'); });
  it('dominio simples carga e saque', () => { const d = carregarDominioSimples(iniciarDominioSimples()); expect(imunidadeDominioSimples(d)).toBe(true); expect(liberarSaque(d).ok).toBe(true); });
  it('amplificacao por grau', () => { expect(amplificacaoNeutraliza(5, 5)).toBe(true); expect(amplificacaoNeutraliza(5, 6)).toBe(false); });
  it('dez sombras e totalidade', () => { expect(DEZ_SOMBRAS.length).toBe(10); expect(inventarioSombra(9)).toBe(3); expect(podeTotalidade('cao-divino-branco')).toBe('cao-divino-totalidade'); });
  it('dedo do sukuna 1 a cada 10 rounds', () => { const e0 = dedoEstadoInicial(); expect(podeConsumirDedo(e0, 1)).toBe(true); const e1 = consumirDedo(e0, 1); expect(e1.consumidos).toBe(1); expect(podeConsumirDedo(e1, 2)).toBe(false); });
});
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: sistemas do cadastro" || echo nada
git pull --rebase --autostash origin main || true
git push