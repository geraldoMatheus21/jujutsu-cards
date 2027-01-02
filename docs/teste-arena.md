# Teste manual — Arena Jujutsu Cards

- [ ] Abrir a aba Arena: 2 fichas carregam, jogador ativo destacado.
- [ ] Ataque Básico: log de acerto, dano, PV diminui.
- [ ] Arte marcial (carta na mão): gasta EA, aplica dano, faixa de alcance.
- [ ] Ativar Barreira: barreira sobe, EA debita.
- [ ] Próximo Turno: só troca após ter agido (flag agiu).
- [ ] Reação: atacar e escolher carta no ModalReacao; PV/EA ajustam.
- [ ] Condição: ativar "Névoa Amaldiçoada" e ver condMods na faixa.
- [ ] Distância: régua avança/recua; ataque fora do alcance dá fora_de_alcance.
- [ ] Modo CPU: botão "CPU joga" quando p2.
- [ ] Fim: Partida encerrada → ModalFimPartida; Exportar Replay (JSON); onReiniciar.
- [ ] Replay: escolher o JSON exportado e andar com <->.

## Checklist manual (wireframe)
1. ArenaLayout: topo (alvo + 5x5) / centro (tabuleiro) / coluna (log + fila)
2. TopoArena: alvo com foco; placar 5x5 reflete alma
3. ColunaDireita: filtros P1/P2/HEX/SISTEMA
4. ZoomControles: + / - / reset
5. Docks: Ataque, Condicoes, FilaMovimento 3-3-3-5, CartaoFeiticeiro, Skills, Artes Marciais
6. PainelAtributos: 10 linhas + nucleo cor

## Panorama do que falta testar (2027-01-02)
- [ ] vitest full (contar suites novas)
- [ ] Arena: layout 3 zonas, topo, coluna, docks, zoom, destaque, clique
- [ ] POV: visao/presenca
- [ ] 22 fichas no select
- [ ] ligacoes pendentes (botIa/App/replayExport)
- [ ] 9 falhas pre-existentes
