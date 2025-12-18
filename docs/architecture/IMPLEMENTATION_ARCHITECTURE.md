# Implementation Architecture Document

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Project Structure](#1-project-structure)
2. [Module Organization](#2-module-organization)
3. [Design Patterns](#3-design-patterns)
4. [Component Implementation](#4-component-implementation)
5. [Styling Architecture](#5-styling-architecture)
6. [Animation System](#6-animation-system)
7. [Build Configuration](#7-build-configuration)
8. [Code Quality](#8-code-quality)

---

## 1. Project Structure

### 1.1 Directory Layout

```
tic-tac-toe/
|-- src/
|   |-- components/           # React components
|   |   |-- App/
|   |   |   |-- App.tsx
|   |   |   |-- App.module.css
|   |   |-- Game/
|   |   |   |-- Game.tsx
|   |   |   |-- Game.module.css
|   |   |   |-- useGameLogic.ts
|   |   |-- Board/
|   |   |   |-- Board.tsx
|   |   |   |-- Board.module.css
|   |   |-- Cell/
|   |   |   |-- Cell.tsx
|   |   |   |-- Cell.module.css
|   |   |-- Header/
|   |   |   |-- Header.tsx
|   |   |   |-- Header.module.css
|   |   |-- GameStatus/
|   |   |   |-- GameStatus.tsx
|   |   |   |-- GameStatus.module.css
|   |   |-- ResetButton/
|   |   |   |-- ResetButton.tsx
|   |   |   |-- ResetButton.module.css
|   |-- utils/                 # Pure utility functions
|   |   |-- gameLogic.ts       # Win/draw detection
|   |   |-- constants.ts       # Game constants
|   |-- types/                 # TypeScript interfaces
|   |   |-- game.ts
|   |-- styles/                # Global styles
|   |   |-- variables.css      # CSS custom properties
|   |   |-- global.css         # Base styles, reset
|   |-- main.tsx               # Application entry point
|   |-- vite-env.d.ts          # Vite type declarations
|-- public/
|   |-- favicon.svg
|-- dist/                      # Production build output
|-- index.html                 # HTML template
|-- package.json
|-- tsconfig.json
|-- tsconfig.node.json
|-- vite.config.ts
```

### 1.2 File Naming Conventions

| Type | Convention | Example |
|------|------------|---------|
| Components | PascalCase | `Game.tsx`, `Board.tsx` |
| CSS Modules | component.module.css | `Game.module.css` |
| Utilities | camelCase | `gameLogic.ts` |
| Types | camelCase | `game.ts` |
| Hooks | camelCase with use prefix | `useGameLogic.ts` |

---

## 2. Module Organization

### 2.1 Components Module

Each component follows a co-located file structure:

```
Component/
|-- Component.tsx          # React component
|-- Component.module.css   # Scoped styles
|-- useComponentLogic.ts   # Custom hook (optional)
|-- Component.test.tsx     # Tests (future)
```

**Benefits:**
- Related files are together
- Easy to navigate and maintain
- Clear ownership boundaries
- Simple to relocate or refactor

### 2.2 Utils Module

Pure functions with no side effects:

```typescript
// gameLogic.ts
export function checkWinner(board: Board): WinResult { ... }
export function checkDraw(board: Board): boolean { ... }

// constants.ts
export const WIN_COMBINATIONS: readonly number[][] = [...];
export const INITIAL_GAME_STATE: GameState = {...};
```

**Characteristics:**
- No React dependencies
- Easily testable
- Deterministic outputs
- No external state

### 2.3 Types Module

Centralized TypeScript definitions:

```typescript
// game.ts
export type Player = 'X' | 'O';
export type CellValue = Player | null;
export type Board = CellValue[];
export type GameStatus = 'playing' | 'won' | 'draw';

export interface GameState {
  board: Board;
  currentPlayer: Player;
  winner: Player | null;
  winningLine: number[] | null;
  gameStatus: GameStatus;
}
```

### 2.4 Styles Module

Global styling infrastructure:

```
styles/
|-- variables.css    # Design tokens (colors, spacing, etc.)
|-- global.css       # CSS reset, base styles, fonts
```

---

## 3. Design Patterns

### 3.1 Custom Hooks Pattern

Game logic is extracted into a custom hook for separation of concerns:

```typescript
// useGameLogic.ts
export function useGameLogic(): UseGameLogicReturn {
  const [gameState, setGameState] = useState<GameState>(INITIAL_GAME_STATE);

  const handleCellClick = useCallback((index: number) => {
    // State update logic
  }, []);

  const handleReset = useCallback(() => {
    // Reset logic
  }, []);

  return {
    ...gameState,
    handleCellClick,
    handleReset,
  };
}
```

**Benefits:**
- Separates logic from presentation
- Makes Game component cleaner
- Logic is reusable
- Easier to test

### 3.2 Presentational Components Pattern

Most components are presentational (stateless):

```typescript
// Header.tsx - Pure presentational component
function Header({ currentPlayer, gameStatus }: HeaderProps) {
  return (
    <header className={styles.header}>
      <h1 className={styles.title}>Tic-Tac-Toe</h1>
      {/* Render based on props */}
    </header>
  );
}
```

**Component Classification:**

| Component | Type | Reason |
|-----------|------|--------|
| App | Container | Application shell |
| Game | Container | Owns state via hook |
| Header | Presentational | Props only |
| Board | Presentational | Props only |
| Cell | Presentational | Props only |
| GameStatus | Presentational | Props only |
| ResetButton | Presentational | Props only |

### 3.3 Props Drilling Pattern

With a shallow component hierarchy (max 2 levels), props drilling is acceptable:

```
Game (state owner)
  |
  +-- props --> Header
  +-- props --> Board
  |               |
  |               +-- props --> Cell (x9)
  +-- props --> GameStatus
  +-- props --> ResetButton
```

**Why not Context?**
- Only 2 levels of nesting
- State is concentrated in one component
- Adding Context adds complexity without benefit

### 3.4 Composition Pattern

Components compose together cleanly:

```typescript
// Game.tsx
function Game() {
  const { board, currentPlayer, ... } = useGameLogic();

  return (
    <motion.div className={styles.game}>
      <Header currentPlayer={currentPlayer} gameStatus={gameStatus} />
      <Board board={board} onCellClick={handleCellClick} ... />
      <GameStatus gameStatus={gameStatus} winner={winner} />
      <ResetButton onReset={handleReset} />
    </motion.div>
  );
}
```

---

## 4. Component Implementation

### 4.1 App Component

**Purpose:** Application shell and layout container

```typescript
function App() {
  return (
    <div className={styles.app}>
      <Game />
    </div>
  );
}
```

**Responsibilities:**
- Provides max-width container
- Centers content
- Entry point for component tree

### 4.2 Game Component

**Purpose:** Game orchestration and state management

**Key Features:**
- Uses `useGameLogic` hook for state
- Passes props to child components
- Handles animation variants for container

**Animation Variants:**
```typescript
const containerVariants = {
  hidden: { opacity: 0, y: 20 },
  visible: {
    opacity: 1,
    y: 0,
    transition: {
      duration: 0.6,
      staggerChildren: 0.1,
    },
  },
};
```

### 4.3 Board Component

**Purpose:** 3x3 grid container, delegates to Cell components

**Props Interface:**
```typescript
interface BoardProps {
  board: Board;              // Array of 9 cell values
  winningLine: number[];     // Indices of winning cells
  onCellClick: (index: number) => void;
  disabled: boolean;         // Game is over
}
```

**Accessibility:**
- `role="grid"` for screen readers
- `aria-label="Tic-Tac-Toe board"`

### 4.4 Cell Component

**Purpose:** Individual cell, handles click and displays mark

**Props Interface:**
```typescript
interface CellProps {
  value: CellValue;          // 'X', 'O', or null
  index: number;             // Position (0-8)
  isWinning: boolean;        // Part of winning line
  onClick: () => void;
  disabled: boolean;
}
```

**Key Features:**
- Animated SVG marks (X and O)
- Keyboard accessibility (Enter/Space)
- Winning cell glow animation
- Hover/tap feedback

### 4.5 Header Component

**Purpose:** Title and turn indicator

**Animation:** Turn indicator animates when switching players using `AnimatePresence`.

### 4.6 GameStatus Component

**Purpose:** Announce game outcome (win or draw)

**Visibility:** Only visible when `gameStatus !== 'playing'`

**Animation:** Spring animation with scale and fade.

### 4.7 ResetButton Component

**Purpose:** Reset game to initial state

**Animation:** Hover scale and glow effect.

---

## 5. Styling Architecture

### 5.1 CSS Custom Properties (Design Tokens)

All design values are defined in `variables.css`:

```css
:root {
  /* Colors */
  --color-bg-primary: #0a0a0f;
  --color-x: #f472b6;
  --color-o: #22d3ee;

  /* Typography */
  --font-family: 'Inter', system-ui, sans-serif;
  --font-size-lg: 1.25rem;

  /* Spacing */
  --spacing-4: 1rem;

  /* Layout */
  --cell-size: min(100px, 22vw);
}
```

**Categories:**
- Color palette (backgrounds, text, accents, player colors)
- Typography (font family, sizes, weights)
- Spacing scale
- Border radii
- Shadows
- Transitions
- Layout variables

### 5.2 CSS Modules

Each component has scoped styles:

```typescript
// Game.tsx
import styles from './Game.module.css';

<div className={styles.game}>
```

**Benefits:**
- Automatic class name scoping
- No global namespace pollution
- Co-located with components
- Build-time extraction (no runtime cost)

### 5.3 Responsive Design

Mobile breakpoint at 480px:

```css
@media (max-width: 480px) {
  :root {
    --cell-size: min(80px, 25vw);
    --board-gap: 6px;
    --font-size-3xl: 2rem;
  }
}
```

### 5.4 Color System

| Token | Value | Usage |
|-------|-------|-------|
| --color-x | #f472b6 | Player X (pink) |
| --color-o | #22d3ee | Player O (cyan) |
| --color-win | #fbbf24 | Winning highlight (gold) |
| --color-accent | #6366f1 | UI accents (indigo) |

---

## 6. Animation System

### 6.1 Framer Motion Integration

All animations use Framer Motion's declarative API:

```typescript
import { motion, AnimatePresence } from 'framer-motion';

<motion.div
  variants={containerVariants}
  initial="hidden"
  animate="visible"
/>
```

### 6.2 Animation Catalog

| Animation | Component | Type | Duration |
|-----------|-----------|------|----------|
| Container fade-in | Game | Entrance | 0.6s |
| Cell stagger | Board | Entrance | 0.05s delay |
| Mark appear | Cell | Spring | ~0.3s |
| Line draw | Cell (SVG) | Path animation | 0.3-0.4s |
| Turn switch | Header | Fade/slide | 0.2s |
| Status appear | GameStatus | Spring | ~0.3s |
| Winning glow | Cell | Pulse loop | 1.5s |
| Button hover | ResetButton | Scale | Instant |

### 6.3 Animation Variants

**Container (stagger children):**
```typescript
const containerVariants = {
  hidden: { opacity: 0, y: 20 },
  visible: {
    opacity: 1, y: 0,
    transition: { staggerChildren: 0.1 }
  }
};
```

**Mark (spring physics):**
```typescript
const markVariants = {
  hidden: { scale: 0, opacity: 0 },
  visible: {
    scale: 1, opacity: 1,
    transition: { type: 'spring', stiffness: 300, damping: 20 }
  }
};
```

**Winning glow (infinite loop):**
```typescript
const winningVariants = {
  winning: {
    boxShadow: ['...', '...', '...'],
    transition: { duration: 1.5, repeat: Infinity, repeatType: 'reverse' }
  }
};
```

---

## 7. Build Configuration

### 7.1 Vite Configuration

```typescript
// vite.config.ts
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
});
```

**Features:**
- Hot Module Replacement (HMR)
- TypeScript compilation
- CSS Modules support (built-in)
- Production optimization

### 7.2 TypeScript Configuration

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "moduleResolution": "bundler",
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true
  }
}
```

**Key Settings:**
- ES2020 target for modern browsers
- React JSX transform (no import React needed)
- Strict mode enabled
- Unused code detection

### 7.3 Build Commands

```bash
# Development server
npm run dev

# Production build
npm run build

# Preview production build
npm run preview

# Lint code
npm run lint
```

---

## 8. Code Quality

### 8.1 TypeScript Best Practices

- All props are typed with interfaces
- Explicit return types on functions
- No `any` types
- Strict null checks enabled

### 8.2 Component Best Practices

- Functional components only
- Hooks for state and side effects
- Memoized callbacks with `useCallback`
- Props destructuring

### 8.3 Accessibility

- Semantic HTML elements
- ARIA labels on interactive elements
- Keyboard navigation support
- Focus indicators
- Screen reader announcements

### 8.4 Code Organization

- One component per file
- Related files co-located
- Pure functions in utils
- Types in dedicated module
