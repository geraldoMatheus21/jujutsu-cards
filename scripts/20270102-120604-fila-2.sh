cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/replaySnapshot.ts <<'EOF'
import type{PartidaEstado}from'../types/game';
import{segmentosAlma}from'../types/game';
export interface SnapshotReplay{turno:number;posicoes:{p1:{q:number;r:number};p2:{q:number;r:number}};alma:{p1:number;p2:number};switchEa:{p1:string;p2:string};pontos_movimento:number}
export function gerarSnapshot(p:PartidaEstado):SnapshotReplay{const a=p.jogadores.p1,b=p.jogadores.p2;return{turno:p.turno_atual,posicoes:p.posicao_hex??{p1:{q:-3,r:0},p2:{q:3,r:0}},alma:{p1:segmentosAlma(a.pv_atual,a.pv_max),p2:segmentosAlma(b.pv_atual,b.pv_max)},switchEa:{p1:a.estado_foguinho,p2:b.estado_foguinho},pontos_movimento:p.pontos_movimento??0}}
EOF
cat > src/engine/bootValidacao.ts <<'EOF'
import{validarTudo}from'../data/loader';
export function validarBoot(){const r=validarTudo();if(!r.ok)console.warn('[boot] erros:',r.erros);return r}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "replay snapshot + validarBoot (slots 49-50)" || echo nada
git pull --rebase --autostash origin main || true
git push