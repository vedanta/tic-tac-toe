# Data Architecture Document

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Overview](#1-overview)
2. [Type Definitions](#2-type-definitions)
3. [State Management](#3-state-management)
4. [State Transitions](#4-state-transitions)
5. [Data Flow](#5-data-flow)
6. [Game Logic](#6-game-logic)
7. [Constants](#7-constants)

---

## 1. Overview

Tic-Tac-Toe is a stateless client-side application. All data exists in memory within React component state. There is no persistent storage, no backend API, and no database.

### Data Characteristics

| Characteristic | Value |
|----------------|-------|
| Persistence | None (in-memory only) |
| Storage | React useState hook |
| Scope | Single browser session |
| Size | ~100 bytes |
| Complexity | Simple, flat structure |

---

## 2. Type Definitions

### 2.1 Core Types

Located in `src/types/game.ts`:

```typescript
/**
 * Player identifier - either 'X' or 'O'
 */
export type Player = 'X' | 'O';

/**
 * Value of a single cell - either a player mark or empty (null)
 */
export type CellValue = Player | null;

/**
 * The game board represented as an array of 9 cells
 * Index mapping:
 *   0 | 1 | 2
 *   ---------
 *   3 | 4 | 5
 *   ---------
 *   6 | 7 | 8
 */
export type Board = CellValue[];

/**
 * Current status of the game
 * - 'playing': Game in progress
 * - 'won': A player has won
 * - 'draw': All cells filled, no winner
 */
export type GameStatus = 'playing' | 'won' | 'draw';

/**
 * Complete game state
 */
export interface GameState {
  board: Board;
  currentPlayer: Player;
  winner: Player | null;
  winningLine: number[] | null;
  gameStatus: GameStatus;
}

/**
 * Result of checking for a winner
 */
export interface WinResult {
  winner: Player | null;
  line: number[] | null;
}
```

### 2.2 Type Relationships

```
GameState
  |
  +-- board: Board (CellValue[])
  |     |
  |     +-- CellValue = Player | null
  |           |
  |           +-- Player = 'X' | 'O'
  |
  +-- currentPlayer: Player
  |
  +-- winner: Player | null
  |
  +-- winningLine: number[] | null
  |
  +-- gameStatus: GameStatus
        |
        +-- 'playing' | 'won' | 'draw'
```

---

## 3. State Management

### 3.1 State Location

All game state is managed by the `useGameLogic` custom hook, which is used by the `Game` component.

```typescript
// Game.tsx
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

  // ... render components with this state
}
```

### 3.2 State Shape

```typescript
// useGameLogic.ts
const [gameState, setGameState] = useState<GameState>(INITIAL_GAME_STATE);
```

**Initial State:**
```typescript
const INITIAL_GAME_STATE: GameState = {
  board: [null, null, null, null, null, null, null, null, null],
  currentPlayer: 'X',
  winner: null,
  winningLine: null,
  gameStatus: 'playing',
};
```

### 3.3 State Updates

State is updated immutably using the `setGameState` function:

```typescript
const handleCellClick = useCallback((index: number) => {
  setGameState((prevState) => {
    // Return new state object, never mutate prevState
    const newBoard = [...prevState.board];
    newBoard[index] = prevState.currentPlayer;

    return {
      ...prevState,
      board: newBoard,
      // ... other updates
    };
  });
}, []);
```

### 3.4 Why useState over Alternatives

| Alternative | Why Not Used |
|-------------|--------------|
| Context | Overkill - state doesn't need to skip levels |
| Redux | Massive over-engineering for 5 state values |
| Zustand | Unnecessary for single-component state |
| useReducer | useState is sufficient; reducers add indirection |

---

## 4. State Transitions

### 4.1 State Machine Diagram

```
                 GAME START
                     |
                     v
              +-------------+
              |   PLAYING   |<---------+
              +-------------+          |
                /    |    \            |
               /     |     \           |
              v      v      v          |
         [X wins] [O wins] [Draw]      |
              \      |      /          |
               \     |     /           |
                v    v    v            |
              +-------------+          |
              |   GAME_END  |          |
              +-------------+          |
                     |                 |
                     v                 |
                 [RESET]---------------+
```

### 4.2 Transition Events

| Event | Precondition | Action | Result |
|-------|--------------|--------|--------|
| CELL_CLICK | `gameStatus === 'playing'` AND `board[index] === null` | Update board, check win/draw | PLAYING, WON, or DRAW |
| RESET | Any state | Reset to initial | PLAYING |

### 4.3 Cell Click State Transition

```typescript
// Pseudocode for handleCellClick
function handleCellClick(index: number) {
  // Guard: Only allow clicks during active game
  if (gameStatus !== 'playing') return currentState;

  // Guard: Only allow clicks on empty cells
  if (board[index] !== null) return currentState;

  // Action: Place mark
  newBoard = [...board];
  newBoard[index] = currentPlayer;

  // Check: Did current player win?
  winResult = checkWinner(newBoard);
  if (winResult.winner) {
    return {
      board: newBoard,
      winner: winResult.winner,
      winningLine: winResult.line,
      gameStatus: 'won',
      currentPlayer: currentPlayer,  // Keep for display
    };
  }

  // Check: Is it a draw?
  if (checkDraw(newBoard)) {
    return {
      board: newBoard,
      gameStatus: 'draw',
      winner: null,
      winningLine: null,
      currentPlayer: currentPlayer,
    };
  }

  // Continue: Switch players
  nextPlayer = currentPlayer === 'X' ? 'O' : 'X';
  return {
    board: newBoard,
    currentPlayer: nextPlayer,
    gameStatus: 'playing',
    winner: null,
    winningLine: null,
  };
}
```

### 4.4 Reset State Transition

```typescript
function handleReset() {
  return {
    board: Array(9).fill(null),
    currentPlayer: 'X',
    winner: null,
    winningLine: null,
    gameStatus: 'playing',
  };
}
```

---

## 5. Data Flow

### 5.1 Props Flow (Top-Down)

```
Game (State Owner)
  |
  |-- currentPlayer, gameStatus --> Header
  |
  |-- board, winningLine, onCellClick, disabled --> Board
  |     |
  |     +-- value, index, isWinning, onClick, disabled --> Cell (x9)
  |
  |-- gameStatus, winner --> GameStatus
  |
  |-- onReset --> ResetButton
```

### 5.2 Events Flow (Bottom-Up)

```
Cell onClick()
    |
    v
Board onCellClick(index)
    |
    v
Game handleCellClick(index)
    |
    v
useGameLogic setGameState()
    |
    v
React re-renders affected components
```

### 5.3 Component-to-Data Mapping

| Component | Reads | Writes |
|-----------|-------|--------|
| Game | All state fields | Via handlers |
| Header | currentPlayer, gameStatus | - |
| Board | board, winningLine | onCellClick |
| Cell | value, isWinning | onClick |
| GameStatus | gameStatus, winner | - |
| ResetButton | - | onReset |

---

## 6. Game Logic

### 6.1 Win Detection

Located in `src/utils/gameLogic.ts`:

```typescript
export function checkWinner(board: Board): WinResult {
  for (const [a, b, c] of WIN_COMBINATIONS) {
    if (board[a] && board[a] === board[b] && board[a] === board[c]) {
      return { winner: board[a] as Player, line: [a, b, c] };
    }
  }
  return { winner: null, line: null };
}
```

**Algorithm:**
1. Iterate through all 8 winning combinations
2. Check if all three cells in a combination:
   - Are not null (have a mark)
   - Have the same mark (all X or all O)
3. Return winner and winning line indices
4. If no winner found, return nulls

### 6.2 Draw Detection

```typescript
export function checkDraw(board: Board): boolean {
  return board.every((cell) => cell !== null);
}
```

**Algorithm:**
1. Check if every cell is filled (not null)
2. This function is only called after checking for a winner
3. If all cells are filled and no winner, it's a draw

### 6.3 Logic Purity

Both `checkWinner` and `checkDraw` are **pure functions**:

- No side effects
- Same input always produces same output
- No external state dependencies
- Easily testable

---

## 7. Constants

### 7.1 Win Combinations

Located in `src/utils/constants.ts`:

```typescript
export const WIN_COMBINATIONS: readonly number[][] = [
  [0, 1, 2], // Top row
  [3, 4, 5], // Middle row
  [6, 7, 8], // Bottom row
  [0, 3, 6], // Left column
  [1, 4, 7], // Middle column
  [2, 5, 8], // Right column
  [0, 4, 8], // Diagonal top-left to bottom-right
  [2, 4, 6], // Diagonal top-right to bottom-left
] as const;
```

### 7.2 Board Index Mapping

Visual representation of board indices:

```
+---+---+---+
| 0 | 1 | 2 |
+---+---+---+
| 3 | 4 | 5 |
+---+---+---+
| 6 | 7 | 8 |
+---+---+---+
```

### 7.3 Initial Game State

```typescript
export const INITIAL_GAME_STATE: GameState = {
  board: Array(9).fill(null),
  currentPlayer: 'X',
  winner: null,
  winningLine: null,
  gameStatus: 'playing',
};
```

---

## 8. Data Validation

### 8.1 Input Validation

Cell click validation happens in `handleCellClick`:

```typescript
// Guard 1: Game must be in progress
if (prevState.gameStatus !== 'playing') {
  return prevState;
}

// Guard 2: Cell must be empty
if (prevState.board[index] !== null) {
  return prevState;
}
```

### 8.2 Type Safety

TypeScript ensures type safety at compile time:

```typescript
// Can only be 'X' or 'O'
type Player = 'X' | 'O';

// Can only be valid states
type GameStatus = 'playing' | 'won' | 'draw';

// Board is always exactly 9 cells
type Board = CellValue[];
```

### 8.3 Immutability

State is never mutated directly:

```typescript
// Create new array instead of mutating
const newBoard = [...prevState.board];
newBoard[index] = prevState.currentPlayer;

// Create new state object
return {
  ...prevState,
  board: newBoard,
};
```
