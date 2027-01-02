cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src || { echo "FALTA src $(pwd)"; exit 1; }
cat > src/engine/amplificacao.ts <<'EOF'
/** Amplificação de Domínio — carta única, neutralização por nível (Cadastro). */
export interface AmplificacaoEstado { ativa: boolean; usada: boolean; grau: number }

export function podeAtivarAmplificacao(estado: AmplificacaoEstado): boolean { return !estado.usada && !estado.ativa; }

export function amplificacaoNeutraliza(grauUsuario: number, grauInimigo: number): boolean { return grauInimigo <= grauUsuario; }

export function bloqueiaTecnicaInata(e: AmplificacaoEstado): boolean { return e.ativa; }

export function permiteAtaqueFisico(_e: AmplificacaoEstado): boolean { return true; }
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "amplificacao: carta unica + neutralizacao por grau" || echo nada
git pull --rebase --autostash origin main || true
git push