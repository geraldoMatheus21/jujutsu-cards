cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/dominio.ts || { echo "FALTA dominio $(pwd)"; exit 1; }
cat >> src/engine/dominio.ts <<'EOF'

export interface DominioEstado { arquetipo: ArquetipoDominio; ativo: boolean; turnos: number; alvos: string[]; custo_ea: number }

export function criarDominio(arquetipo: ArquetipoDominio, alvos: string[], ea_max: number): DominioEstado {
  return { arquetipo, ativo: true, turnos: 0, alvos, custo_ea: custoEaDominio(ea_max) };
}

export function efeitoAcertoGarantido(d: DominioEstado, alvoId: string): boolean {
  return d.ativo && d.arquetipo === 1 && d.alvos.includes(alvoId);
}

export function multBuffTerritorial(d: DominioEstado): number {
  return d.ativo && d.arquetipo === 2 ? 1.5 : 1;
}

export function danoContinuoAberto(d: DominioEstado, danoBase: number): number {
  return d.ativo && d.arquetipo === 3 ? danoBase : 0;
}

export function resolverDueloDominio(eaA: number, atributoA: number, eaB: number, atributoB: number): 'a' | 'b' | 'empate' {
  const fa = eaA * atributoA; const fb = eaB * atributoB;
  return fa === fb ? 'empate' : fa > fb ? 'a' : 'b';
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dominio: estado + 3 arquetipos + duelo" || echo nada
git pull --rebase --autostash origin main || true
git push