cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src || { echo "FALTA src $(pwd)"; exit 1; }
cat > src/engine/dezSombras.ts <<'EOF'
/** Dez Sombras — catálogo + inventário na sombra + Totalidade (Cadastro). */
export interface ShikigamiCatalogo { id: string; nome: string; arco: string; descricao: string }

export const DEZ_SOMBRAS: ShikigamiCatalogo[] = [
  { id: 'cao-divino-branco', nome: 'Cão Divino Branco', arco: 'morte-do-feto', descricao: 'Rastreio (LoS/farejar) e flanqueio.' },
  { id: 'cao-divino-preto', nome: 'Cão Divino Preto', arco: 'morte-do-feto', descricao: 'Rastreio e flanqueio; funde com o Branco.' },
  { id: 'nue', nome: 'Nue', arco: 'morte-do-feto', descricao: 'Ataque elétrico à distância até 5 casas.' },
  { id: 'gama', nome: 'Gama (Sapos)', arco: 'morte-do-feto', descricao: 'Puxa aliado/inimigo 1-6 casas ou intercepta golpe.' },
  { id: 'orochi', nome: 'Grande Serpente (Orochi)', arco: 'morte-do-feto', descricao: 'Mordida imobiliza 1 turno.' },
  { id: 'bansho', nome: 'Elefante Máximo (Bansho)', arco: 'intercambio', descricao: 'Jato de água em área, empurrão, alto custo EA.' },
  { id: 'coelhos', nome: 'Coelhos em Fuga', arco: 'intercambio', descricao: 'Distração em área, ocultação, reposiciona até 6 casas.' },
  { id: 'touro', nome: 'Touro Perfurador', arco: 'pos-intercambio', descricao: 'Investida linear de alto impacto.' },
  { id: 'cervo', nome: 'Cervo Circular', arco: 'pos-intercambio', descricao: 'Suporte/cura por EA positiva.' },
  { id: 'mahoraga', nome: 'General Divino Mahoraga', arco: 'shibuya', descricao: 'Invocação de risco extremo.' },
];

export function inventarioSombra(qtd: number): number { return Math.max(0, Math.min(3, Math.floor(qtd))); }

export function podeTotalidade(destruido: string): string | null {
  if (destruido === 'cao-divino-branco' || destruido === 'cao-divino-preto') return 'cao-divino-totalidade';
  return null;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dezSombras: catalogo 10 + inventario + totalidade" || echo nada
git pull --rebase --autostash origin main || true
git push