# Jujutsu Cards

Jujutsu Cards é um projeto React + TypeScript + Vite para simular combate tático em arena hexagonal.

## Funcionalidades atuais

- ficha e card dos feiticeiros;
- arena hexagonal com zoom;
- jogador contra CPU;
- seleção de feiticeiro, deck completo e nível de luta;
- movimentos limitados a 3 ações por turno;
- Energia Amaldiçoada ligável/desligável;
- barras de PV/alma e EA;
- range de visão azul;
- barreiras cinzas;
- deck completo com cartas não exclusivas;
- catálogo completo de feiticeiros, habilidades, cartas e movimentos;
- prévia de dano médio sem revelar mitigação do inimigo;
- CPU estratégica com movimentação de feiticeiro e shikigami;
- shikigami Cão Divino, Nue e Orochi como peças no tabuleiro;
- pregos, Ressonância, técnicas e comandos de shikigami.

## Navegação

- **Ficha & Card:** ficha e cartão do personagem.
- **Tabela & Probabilidade:** tabelas e probabilidades.
- **Catálogo Completo:** decks, cartas, skills, técnicas inatas e movimentos.
- **Arena / Mesa de Teste:** preparação e combate.

## Desenvolvimento

```powershell
npm ci
npm run dev
```

## Build

```powershell
npm run build
npm run lint
npx vitest run
```

## Estrutura principal

- `src/components`: interface React.
- `src/engine`: regras, ações, turnos, deck, IA e shikigami.
- `src/data`: carregamento dos dados.
- `data/characters`: fichas dos personagens.
- `data/config/rules-global.json`: regras globais e catálogo de artes marciais.
- `data/decks`: decks auxiliares e shikigamis.

## Estado conhecido / pendências para próximos agentes

Os itens abaixo precisam de validação ou implementação contínua:

- conferir todos os efeitos especiais das técnicas no engine;
- implementar handlers ainda não definidos por personagem;
- testar alcance real em grid hexagonal para todas as cartas;
- confirmar dano médio sem incluir mitigação;
- revisar equilíbrio do nível 4º Grau ao Especial Calamidade;
- testar CPU em níveis 1–7;
- validar reações, condições e barra de barreira;
- validar compra/troca/descartar após remoção da compra;
- revisar responsividade do painel de cartas e da arena;
- testar build, lint e suíte de testes em ambiente Node disponível.

# React + TypeScript + Vite

Projeto baseado no template React + TypeScript + Vite.

This template provides a minimal setup to get React working in Vite with HMR and some ESLint rules.

Currently, two official plugins are available:

- [@vitejs/plugin-react](https://github.com/vitejs/vite-plugin-react/blob/main/packages/plugin-react) uses [Oxc](https://oxc.rs)
- [@vitejs/plugin-react-swc](https://github.com/vitejs/vite-plugin-react/blob/main/packages/plugin-react-swc) uses [SWC](https://swc.rs/)

## React Compiler

The React Compiler is not enabled on this template because of its impact on dev & build performances. To add it, see [this documentation](https://react.dev/learn/react-compiler/installation).

## Expanding the ESLint configuration

If you are developing a production application, we recommend updating the configuration to enable type-aware lint rules:

```js
export default defineConfig([
  globalIgnores(['dist']),
  {
    files: ['**/*.{ts,tsx}'],
    extends: [
      // Other configs...

      // Remove tseslint.configs.recommended and replace with this
      tseslint.configs.recommendedTypeChecked,
      // Alternatively, use this for stricter rules
      tseslint.configs.strictTypeChecked,
      // Optionally, add this for stylistic rules
      tseslint.configs.stylisticTypeChecked,

      // Other configs...
    ],
    languageOptions: {
      parserOptions: {
        project: ['./tsconfig.node.json', './tsconfig.app.json'],
        tsconfigRootDir: import.meta.dirname,
      },
      // other options...
    },
  },
])

```

You can also install [eslint-plugin-react-x](https://npmx.dev/package/eslint-plugin-react-x) and [eslint-plugin-react-dom](https://npmx.dev/package/eslint-plugin-react-dom) for React-specific lint rules:

```js
// eslint.config.js
import reactX from 'eslint-plugin-react-x'
import reactDom from 'eslint-plugin-react-dom'

export default defineConfig([
  globalIgnores(['dist']),
  {
    files: ['**/*.{ts,tsx}'],
    extends: [
      // Other configs...
      // Enable lint rules for React
      reactX.configs['recommended-typescript'],
      // Enable lint rules for React DOM
      reactDom.configs.recommended,
    ],
    languageOptions: {
      parserOptions: {
        project: ['./tsconfig.node.json', './tsconfig.app.json'],
        tsconfigRootDir: import.meta.dirname,
      },
      // other options...
    },
  },
])

```

## Bloco 4 (47-60)
botPov, botHeuristicas, replaySnapshot, bootValidacao, auditoria, helpers de ligacao, testes e docs.
