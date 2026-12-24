cd /workspaces/jujutsu-cards
git pull --rebase
ls resultados | sort | tail -3
id=$(ls resultados | sort | tail -1 | sed 's/\.json$//'); echo $id
jq '{codigo_saida, saida}' resultados/$id.json | head -20
git ls-files | grep logs | tail -3
git show HEAD:.gitignore | grep -i log || echo 'gitignore limpo'