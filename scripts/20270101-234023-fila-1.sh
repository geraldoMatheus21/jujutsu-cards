cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/types/game.ts || { echo "FALTA types/game $(pwd)"; ls -a; exit 1; }
grep -q 'NoveAtributos' src/types/game.ts && { echo 'JA: NoveAtributos'; exit 0; }
cat >> src/types/game.ts <<'EOF'

// ============================================================
// Slot 16 — Categorias de feiticeiro e os 9 atributos
// ============================================================
export type CategoriaFeiticeiro = 'Feiticeiro' | 'Restrição Celestial' | 'Congênita' | 'Receptáculo';

export interface NoveAtributos {
  controle_ea: number;
  forca_bruta: number;
  tecnica_de_luta: number;
  habilidade_armas: number;
  alma: number;
  energia_amaldicoada: number;
  nucleo_switch: number;
  tecnicas_barreira: number;
  precisao_ea: number;
}

export const CAMPOS_ATRIBUTOS_9 = [
  'controle_ea', 'forca_bruta', 'tecnica_de_luta', 'habilidade_armas', 'alma',
  'energia_amaldicoada', 'nucleo_switch', 'tecnicas_barreira', 'precisao_ea',
] as const;

export const ESCALA_ATRIBUTOS = { min: 0, max: 10 } as const;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "types: categorias + 9 atributos (slot 16)" || echo nada
git pull --rebase --autostash origin main || true
git push