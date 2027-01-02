cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/data/loader.ts || { echo "FALTA loader $(pwd)"; ls -a; exit 1; }
grep -q 'validarNoveAtributos' src/data/loader.ts && { echo 'JA: validarNoveAtributos'; exit 0; }
cat >> src/data/loader.ts <<'EOF'

// ============================================================
// Slot 16 — validação dos 9 atributos / categoria
// ============================================================
export const CATEGORIAS_FEITICEIRO = ['Feiticeiro', 'Restrição Celestial', 'Congênita', 'Receptáculo'] as const;

export function validarNoveAtributos(raw: unknown): string[] {
  const erros: string[] = [];
  if (!raw || typeof raw !== 'object') return ['atributos_9 ausente'];
  const r = raw as Record<string, unknown>;
  for (const k of ['controle_ea', 'forca_bruta', 'tecnica_de_luta', 'habilidade_armas', 'alma', 'energia_amaldicoada', 'nucleo_switch', 'tecnicas_barreira', 'precisao_ea']) {
    const v = r[k];
    if (typeof v !== 'number' || !Number.isFinite(v) || v < 0 || v > 10) erros.push(`atributo ${k} fora da escala (${String(v)})`);
  }
  return erros;
}

export function validarCategoriaFeiticeiro(v: unknown): boolean {
  return typeof v === 'string' && (CATEGORIAS_FEITICEIRO as readonly string[]).includes(v);
}

export function validarAtributosDasFichas(): string[] {
  const erros: string[] = [];
  for (const f of getTodasFichas()) {
    const a = (f as unknown as Record<string, unknown>).atributos_9;
    if (a !== undefined) for (const e of validarNoveAtributos(a)) erros.push(`${f.id}: ${e}`);
  }
  return erros;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "loader: validar 9 atributos/categoria (slot 16)" || echo nada
git pull --rebase --autostash origin main || true
git push