# Hex Grid (T120–T136)

Feito: `src/engine/hexGrid.ts` (axial, distância, vizinhos, anéis, linha/LoS, clamp, emAlcanceHex, deslocarHex),
`tests/hexGrid.test.ts`, `data/config/hex-grid.json` (raio 5, pointy-top), `src/components/TabuleiroHex.tsx` (SVG mínimo).

Pendente: ocupação shikigami em hex, flanco, hazards, pan/zoom, destaque de alcance, clique→intenção,
toggle Hex/Régua no ArenaCombateTatico, guard CPU no hex.

## Wireframe helpers (29-46)
- alcanceHex.ts: hexesEmAlcance, hexesComLoS, previaVetor
- cliqueHex.ts: podeClicarHex, hexValidoParaMover
- visaoPov.ts: hexesVisiveis
- hexGrid: hexBorda, hexBordaAleatorio, dentroDoPov, Cortina, dentroDaCortina, cortinaOculta, assinaturaEaZero
