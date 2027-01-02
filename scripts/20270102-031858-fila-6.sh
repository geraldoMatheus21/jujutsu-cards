cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src || { echo "FALTA src $(pwd)"; exit 1; }
cat > src/engine/dominioSimples.ts <<'EOF'
/** Domínio Simples — postura de carga, imunidade e saque (Cadastro). */
export interface DominioSimplesEstado { carga: number; turnos: number; ativo: boolean }

export function iniciarDominioSimples(): DominioSimplesEstado { return { carga: 0, turnos: 0, ativo: false }; }

export function carregarDominioSimples(ds: DominioSimplesEstado): DominioSimplesEstado {
  return { ...ds, carga: Math.min(1, ds.carga + 1), ativo: true, turnos: ds.turnos + 1 };
}

export function imunidadeDominioSimples(ds: DominioSimplesEstado): boolean {
  return ds.ativo && ds.carga >= 1 && ds.turnos <= 5;
}

export function podeManterDominioSimples(ds: DominioSimplesEstado): boolean { return ds.turnos < 5; }
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dominioSimples: carga + imunidade" || echo nada
git pull --rebase --autostash origin main || true
git push