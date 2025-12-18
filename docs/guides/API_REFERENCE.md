# API Reference

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Types](#1-types)
2. [Components](#2-components)
3. [Hooks](#3-hooks)
4. [Utility Functions](#4-utility-functions)
5. [Constants](#5-constants)
6. [CSS Variables](#6-css-variables)

---

## 1. Types

### Location: `src/types/game.ts`

### Player

```typescript
type Player = 'X' | 'O';
```

Represents a player in the game.

| Value | Description |
|-------|-------------|
| `'X'` | Player X (goes first) |
| `'O'` | Player O |

---

### CellValue

```typescript
type CellValue = Player | null;
```

Represents the value of a single cell on the board.

| Value | Description |
|-------|-------------|
| `'X'` | Cell contains X mark |
| `'O'` | Cell contains O mark |
| `null` | Cell is empty |

---

### Board

```typescript
type Board = CellValue[];
```

Represents the game board as an array of 9 cells.

**Index Mapping:**
```
+---+---+---+
| 0 | 1 | 2 |
+---+---+---+
| 3 | 4 | 5 |
+---+---+---+
| 6 | 7 | 8 |
+---+---+---+
```

---

### GameStatus

```typescript
type GameStatus = 'playing' | 'won' | 'draw';
```

Represents the current status of the game.

| Value | Description |
|-------|-------------|
| `'playing'` | Game is in progress |
| `'won'` | A player has won |
| `'draw'` | Game ended in a draw |

---

### GameState

```typescript
interface GameState {
  board: Board;
  currentPlayer: Player;
  winner: Player | null;
  winningLine: number[] | null;
  gameStatus: GameStatus;
}
```

Complete state of the game.

| Property | Type | Description |
|----------|------|-------------|
| `board` | `Board` | Array of 9 cell values |
| `currentPlayer` | `Player` | Whose turn it is |
| `winner` | `Player \| null` | Winner if game is won |
| `winningLine` | `number[] \| null` | Indices of winning cells |
| `gameStatus` | `GameStatus` | Current game status |

---

### WinResult

```typescript
interface WinResult {
  winner: Player | null;
  line: number[] | null;
}
```

Result of checking for a winner.

| Property | Type | Description |
|----------|------|-------------|
| `winner` | `Player \| null` | Winning player or null |
| `line` | `number[] \| null` | Array of 3 winning cell indices |

---

## 2. Components

### App

**Location:** `src/components/App/App.tsx`

**Description:** Root application component. Provides layout container.

**Props:** None

**Usage:**
```tsx
<App />
```

---

### Game

**Location:** `src/components/Game/Game.tsx`

**Description:** Main game container. Manages game state and orchestrates child components.

**Props:** None

**State:** Uses `useGameLogic` hook

**Usage:**
```tsx
<Game />
```

---

### Header

**Location:** `src/components/Header/Header.tsx`

**Description:** Displays game title and current turn indicator.

**Props:**

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `currentPlayer` | `Player` | Yes | Current player ('X' or 'O') |
| `gameStatus` | `GameStatus` | Yes | Current game status |

**Usage:**
```tsx
<Header currentPlayer="X" gameStatus="playing" />
```

---

### Board

**Location:** `src/components/Board/Board.tsx`

**Description:** Renders the 3x3 game grid with 9 Cell components.

**Props:**

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `board` | `Board` | Yes | Array of 9 cell values |
| `winningLine` | `number[] \| null` | Yes | Indices of winning cells |
| `onCellClick` | `(index: number) => void` | Yes | Handler for cell clicks |
| `disabled` | `boolean` | Yes | Whether cells are clickable |

**Usage:**
```tsx
<Board
  board={[null, 'X', null, 'O', null, null, null, null, null]}
  winningLine={null}
  onCellClick={(index) => handleClick(index)}
  disabled={false}
/>
```

---

### Cell

**Location:** `src/components/Cell/Cell.tsx`

**Description:** Individual cell on the game board. Displays mark and handles interaction.

**Props:**

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `value` | `CellValue` | Yes | Cell content ('X', 'O', or null) |
| `index` | `number` | Yes | Cell position (0-8) |
| `isWinning` | `boolean` | Yes | Whether cell is part of winning line |
| `onClick` | `() => void` | Yes | Handler for click |
| `disabled` | `boolean` | Yes | Whether cell is clickable |

**Usage:**
```tsx
<Cell
  value="X"
  index={0}
  isWinning={false}
  onClick={() => handleClick()}
  disabled={false}
/>
```

---

### GameStatus

**Location:** `src/components/GameStatus/GameStatus.tsx`

**Description:** Displays game outcome (winner or draw) with animation.

**Props:**

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `gameStatus` | `GameStatus` | Yes | Current game status |
| `winner` | `Player \| null` | Yes | Winning player if game won |

**Usage:**
```tsx
<GameStatus gameStatus="won" winner="X" />
```

**Behavior:**
- Only visible when `gameStatus !== 'playing'`
- Shows "X Wins!" or "O Wins!" for wins
- Shows "It's a Draw!" for draws

---

### ResetButton

**Location:** `src/components/ResetButton/ResetButton.tsx`

**Description:** Button to reset the game.

**Props:**

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `onReset` | `() => void` | Yes | Handler for reset action |

**Usage:**
```tsx
<ResetButton onReset={() => resetGame()} />
```

---

## 3. Hooks

### useGameLogic

**Location:** `src/components/Game/useGameLogic.ts`

**Description:** Custom hook that encapsulates all game logic and state management.

**Returns:**

```typescript
interface UseGameLogicReturn extends GameState {
  handleCellClick: (index: number) => void;
  handleReset: () => void;
}
```

| Property | Type | Description |
|----------|------|-------------|
| `board` | `Board` | Current board state |
| `currentPlayer` | `Player` | Current player |
| `winner` | `Player \| null` | Winner if game won |
| `winningLine` | `number[] \| null` | Winning cell indices |
| `gameStatus` | `GameStatus` | Current game status |
| `handleCellClick` | `(index: number) => void` | Handle cell click |
| `handleReset` | `() => void` | Reset game to initial state |

**Usage:**
```typescript
function Game() {
  const {
    board,
    currentPlayer,
    winner,
    winningLine,
    gameStatus,
    handleCellClick,
    handleReset,
  } = useGameLogic();

  // ... use these values
}
```

**Behavior:**

`handleCellClick(index)`:
- Ignores clicks if game is over
- Ignores clicks on occupied cells
- Places current player's mark
- Checks for winner
- Checks for draw
- Switches player if game continues

`handleReset()`:
- Resets board to empty
- Sets current player to 'X'
- Clears winner and winning line
- Sets game status to 'playing'

---

## 4. Utility Functions

### checkWinner

**Location:** `src/utils/gameLogic.ts`

**Description:** Checks if there is a winner on the current board.

**Signature:**
```typescript
function checkWinner(board: Board): WinResult
```

**Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `board` | `Board` | Current game board |

**Returns:** `WinResult` object with winner and winning line

**Example:**
```typescript
const board = ['X', 'X', 'X', null, 'O', 'O', null, null, null];
const result = checkWinner(board);
// result = { winner: 'X', line: [0, 1, 2] }
```

---

### checkDraw

**Location:** `src/utils/gameLogic.ts`

**Description:** Checks if the game is a draw (board full with no winner).

**Signature:**
```typescript
function checkDraw(board: Board): boolean
```

**Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `board` | `Board` | Current game board |

**Returns:** `true` if all cells are filled, `false` otherwise

**Example:**
```typescript
const board = ['X', 'O', 'X', 'O', 'X', 'O', 'O', 'X', 'O'];
const isDraw = checkDraw(board);
// isDraw = true
```

**Note:** This function only checks if the board is full. Call `checkWinner` first to determine if there is actually a draw.

---

## 5. Constants

### WIN_COMBINATIONS

**Location:** `src/utils/constants.ts`

**Description:** All possible winning combinations.

**Type:** `readonly number[][]`

**Value:**
```typescript
const WIN_COMBINATIONS = [
  [0, 1, 2], // Top row
  [3, 4, 5], // Middle row
  [6, 7, 8], // Bottom row
  [0, 3, 6], // Left column
  [1, 4, 7], // Middle column
  [2, 5, 8], // Right column
  [0, 4, 8], // Diagonal (top-left to bottom-right)
  [2, 4, 6], // Diagonal (top-right to bottom-left)
];
```

---

### INITIAL_GAME_STATE

**Location:** `src/utils/constants.ts`

**Description:** Initial state for a new game.

**Type:** `GameState`

**Value:**
```typescript
const INITIAL_GAME_STATE: GameState = {
  board: Array(9).fill(null),
  currentPlayer: 'X',
  winner: null,
  winningLine: null,
  gameStatus: 'playing',
};
```

---

## 6. CSS Variables

### Location: `src/styles/variables.css`

### Colors

| Variable | Value | Usage |
|----------|-------|-------|
| `--color-bg-primary` | `#0a0a0f` | Main background |
| `--color-bg-secondary` | `#12121a` | Card backgrounds |
| `--color-surface` | `#1a1a24` | Surface elements |
| `--color-surface-hover` | `#22222e` | Hover states |
| `--color-border` | `#2a2a3a` | Border color |
| `--color-text-primary` | `#f0f0f5` | Primary text |
| `--color-text-secondary` | `#8888a0` | Secondary text |
| `--color-accent` | `#6366f1` | Accent color (indigo) |
| `--color-x` | `#f472b6` | Player X color (pink) |
| `--color-o` | `#22d3ee` | Player O color (cyan) |
| `--color-win` | `#fbbf24` | Win highlight (gold) |

### Typography

| Variable | Value | Usage |
|----------|-------|-------|
| `--font-family` | `'Inter', system-ui, ...` | Font stack |
| `--font-size-base` | `1rem` | Base font size |
| `--font-size-lg` | `1.25rem` | Large text |
| `--font-size-xl` | `1.5rem` | Extra large text |
| `--font-size-2xl` | `2rem` | Heading size |
| `--font-size-3xl` | `2.5rem` | Title size |
| `--font-weight-normal` | `400` | Normal weight |
| `--font-weight-medium` | `500` | Medium weight |
| `--font-weight-semibold` | `600` | Semibold weight |
| `--font-weight-bold` | `700` | Bold weight |

### Spacing

| Variable | Value |
|----------|-------|
| `--spacing-1` | `0.25rem` |
| `--spacing-2` | `0.5rem` |
| `--spacing-3` | `0.75rem` |
| `--spacing-4` | `1rem` |
| `--spacing-6` | `1.5rem` |
| `--spacing-8` | `2rem` |
| `--spacing-12` | `3rem` |
| `--spacing-16` | `4rem` |

### Layout

| Variable | Value | Usage |
|----------|-------|-------|
| `--cell-size` | `min(100px, 22vw)` | Cell dimensions |
| `--board-gap` | `8px` | Gap between cells |

### Effects

| Variable | Value | Usage |
|----------|-------|-------|
| `--radius-sm` | `0.25rem` | Small radius |
| `--radius-md` | `0.5rem` | Medium radius |
| `--radius-lg` | `0.75rem` | Large radius |
| `--radius-xl` | `1rem` | Extra large radius |
| `--shadow-sm` | `0 1px 2px ...` | Small shadow |
| `--shadow-md` | `0 4px 6px ...` | Medium shadow |
| `--shadow-lg` | `0 10px 15px ...` | Large shadow |
| `--transition-fast` | `150ms ease` | Fast transition |
| `--transition-normal` | `250ms ease` | Normal transition |
