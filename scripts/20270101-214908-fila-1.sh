cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f data/config/rules-global.json || P=$(find . -maxdepth 6 -name rules-global.json 2>/dev/null | head -1); [ -n "$P" ] && cd "${P%/data/config/rules-global.json}"; test -f data/config/rules-global.json || { echo "FALTA rules-global $(pwd)"; ls -a; exit 1; }
echo "cwd=$(pwd)"
node - <<'EOF'
const fs=require('fs'),p='data/config/rules-global.json',raw=fs.readFileSync(p,'utf8'),j=JSON.parse(raw);
const m=raw.match(/\n( +)"/),ind=m?m[1].length:2;
if(j.dado_potencia){console.log('dado_potencia ja existe');process.exit(0)}
j.dado_potencia={descricao:'Dado de potencia de EA por grau: rola 1d<faces> e a face vira multiplicador (pct_min..pct_max).',graus:{'4º Grau':{faces:4,pct_min:0.5,pct_max:1},'3º Grau':{faces:6,pct_min:0.6,pct_max:1.1},'2º Grau':{faces:8,pct_min:0.7,pct_max:1.2},'Semi-1º Grau':{faces:10,pct_min:0.8,pct_max:1.3},'1º Grau':{faces:12,pct_min:0.9,pct_max:1.4},Especial:{faces:20,pct_min:1,pct_max:2},'Especial Calamidade':{faces:30,pct_min:1.2,pct_max:2.5}}};
fs.writeFileSync(p,JSON.stringify(j,null,ind)+'\n');
console.log('dado_potencia ok',Object.keys(j.dado_potencia.graus).length);
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dado: potencia por grau (slot 04)" || echo nada
git pull --rebase --autostash origin main || true
git push