cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f data/config/rules-global.json || { echo "FALTA rules-global $(pwd)"; ls -a; exit 1; }
node - <<'EOF'
const fs=require('fs'),p='data/config/rules-global.json',raw=fs.readFileSync(p,'utf8'),j=JSON.parse(raw);
const m=raw.match(/\n( +)"/),ind=m?m[1].length:2;
if(j.kokusen){console.log('kokusen ja existe')}else{j.kokusen={prob:0.05,mult_dano:2.5,restaura_ea_pct:0.1};fs.writeFileSync(p,JSON.stringify(j,null,ind)+'\n');console.log('kokusen ok')}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "rules: kokusen (slot 15)" || echo nada
git pull --rebase --autostash origin main || true
git push