# Implementation Plan: Tic-Tac-Toe

## Principal Developer: Implementation Plan

**Project:** tic-tac-toe
**Date:** 2025-12-17
**Status:** PLANNED
**Owner:** Development Department

---

## 1. Executive Summary

### Project Overview

This document provides the comprehensive implementation plan for the Tic-Tac-Toe web application. The project is a two-player, local multiplayer game designed to validate the agent system pipeline while demonstrating the team's ability to deliver polished, production-quality software.

The primary differentiator is **visual craft**: the game must achieve an "elegant, fancy yet minimal" aesthetic with smooth 60fps animations. This is not just a functional game - it is a demonstration of quality.

### Technology Stack Confirmation

| Layer | Technology | Version | Rationale |
|-------|------------|---------|-----------|
| Framework | React | 18.x | Founder-specified; company standard |
| Build Tool | Vite | 5.x | Fast dev server, modern defaults (ADR-001) |
| Language | TypeScript | 5.x | Type safety, better DX |
| Styling | CSS Modules | - | No runtime cost, scoped styles (ADR-002) |
| Animations | Framer Motion | 10.x | Best-in-class React animations (ADR-003) |
| State | React useState | - | Simple, sufficient for scope (ADR-004) |

### Key Architectural Decisions

1. **Frontend-Only Architecture**: No backend or database required. All game logic runs client-side.

2. **Component Hierarchy**: Six presentation components orchestrated by a single stateful Game component.

3. **State Centralization**: All game state lives in `useGameLogic` custom hook within Game component.

4. **Animation Strategy**: Framer Motion for all transitions, with AnimatePresence for enter/exit animations.

5. **Styling Approach**: CSS Modules with CSS custom properties (variables) for consistent theming.

---

## 2. Technical Analysis

### Architecture Review

The architecture (locked and approved) specifies:

```
App
 |
 +-- Game (main container, manages game state)
      |
      +-- Header (title, current turn indicator)
      |
      +-- Board (3x3 grid container)
      |    |
      |    +-- Cell (x9) (individual clickable squares)
      |
      +-- GameStatus (win/draw announcement)
      |
      +-- ResetButton (play again action)
```

**State Shape:**
```typescript
interface GameState {
  board: (Player | null)[];  // Array of 9 cells
  currentPlayer: Player;      // 'X' | 'O'
  winner: Player | null;
  winningLine: number[] | null;
  gameStatus: 'playing' | 'won' | 'draw';
}
```

### Product Requirements Summary

**Epic 1: Core Gameplay** (6 stories)
- Display 3x3 board
- Place marks on click
- Show turn indicator
- Detect wins (8 patterns)
- Detect draws
- Highlight winning line

**Epic 2: Game Flow** (2 stories)
- Display game outcome
- Reset/Play Again functionality

**Epic 3: Visual Polish** (2 stories)
- Elegant visual design
- Smooth 60fps animations
- Keyboard accessibility (P1)

---

## 3. Implementation Phases

### Phase 1: Project Foundation

**Goal:** Establish project structure and development environment

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T1.1 | Initialize Vite project with React + TypeScript | Setup | - | `npm create vite@latest` with React TS template runs successfully |
| T1.2 | Configure project structure per architecture spec | Setup | T1.1 | All folders match architecture diagram exactly |
| T1.3 | Set up CSS Modules and variables.css | Setup | T1.2 | CSS custom properties defined and importable |
| T1.4 | Install and configure Framer Motion | Setup | T1.1 | Framer Motion installed and basic animation works |
| T1.5 | Create TypeScript types (game.ts) | Setup | T1.2 | All types from architecture exported |
| T1.6 | Create constants (WIN_COMBINATIONS, INITIAL_STATE) | Setup | T1.5 | Constants match architecture spec exactly |

#### Files to Create

```
src/
  types/
    game.ts                 # Player, CellValue, Board, GameState, GameStatus
  utils/
    constants.ts            # WIN_COMBINATIONS, INITIAL_GAME_STATE
  styles/
    variables.css           # CSS custom properties
    global.css              # Reset, base styles, font imports
  main.tsx                  # Entry point (update from template)
  components/
    App/
      App.tsx               # Shell component
      App.module.css
```

#### Deliverables

- [ ] Running dev server with hot reload
- [ ] All folders and files scaffolded
- [ ] Dependencies installed (react, framer-motion, typescript)
- [ ] Type definitions in place
- [ ] CSS variables defined

---

### Phase 2: Core Game Logic

**Goal:** Implement all game mechanics as pure functions and React hook

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T2.1 | Implement checkWinner() function | 1.4 | T1.6 | Returns winner and winning line for all 8 patterns |
| T2.2 | Implement checkDraw() function | 1.5 | T1.6 | Returns true when board full and no winner |
| T2.3 | Create useGameLogic hook (state + handlers) | 1.2, 1.3 | T2.1, T2.2 | Hook returns state and handler functions |
| T2.4 | Implement handleCellClick logic | 1.2 | T2.3 | Click updates board, checks win/draw |
| T2.5 | Implement handleReset logic | 2.2 | T2.3 | Reset returns to INITIAL_GAME_STATE |
| T2.6 | Add turn switching logic | 1.3 | T2.4 | Current player alternates after each valid move |
| T2.7 | Add winning line tracking | 1.6 | T2.1 | winningLine state populated on win |

#### Files to Create/Modify

```
src/
  utils/
    gameLogic.ts            # checkWinner(), checkDraw()
  components/
    Game/
      useGameLogic.ts       # Custom hook with all game state
```

#### Implementation Details

**checkWinner function:**
```typescript
// src/utils/gameLogic.ts
export function checkWinner(board: Board): { winner: Player | null; line: number[] | null } {
  for (const [a, b, c] of WIN_COMBINATIONS) {
    if (board[a] && board[a] === board[b] && board[a] === board[c]) {
      return { winner: board[a], line: [a, b, c] };
    }
  }
  return { winner: null, line: null };
}
```

**checkDraw function:**
```typescript
export function checkDraw(board: Board): boolean {
  return board.every(cell => cell !== null);
}
```

#### Deliverables

- [ ] Pure game logic functions tested manually
- [ ] useGameLogic hook functional
- [ ] All state transitions working correctly

---

### Phase 3: Component Structure

**Goal:** Build all React components with basic functionality

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T3.1 | Create App component shell | Setup | T1.2 | App renders with basic layout |
| T3.2 | Create Game component (wire useGameLogic) | All | T2.3, T3.1 | Game manages state via hook |
| T3.3 | Create Header component (turn indicator) | 1.3 | T3.2 | Shows "X's Turn" / "O's Turn" |
| T3.4 | Create Board component (grid container) | 1.1 | T3.2 | Renders 3x3 CSS grid |
| T3.5 | Create Cell component (clickable squares) | 1.1, 1.2 | T3.4 | Renders mark, handles click |
| T3.6 | Create GameStatus component (outcome display) | 2.1 | T3.2 | Shows win/draw message |
| T3.7 | Create ResetButton component | 2.2 | T3.2 | Triggers handleReset |
| T3.8 | Wire all components together | All | T3.3-T3.7 | Full data flow working |

#### Files to Create

```
src/
  components/
    App/
      App.tsx
      App.module.css
    Game/
      Game.tsx
      Game.module.css
      useGameLogic.ts
    Header/
      Header.tsx
      Header.module.css
    Board/
      Board.tsx
      Board.module.css
    Cell/
      Cell.tsx
      Cell.module.css
    GameStatus/
      GameStatus.tsx
      GameStatus.module.css
    ResetButton/
      ResetButton.tsx
      ResetButton.module.css
```

#### Component Interfaces

```typescript
// Header
interface HeaderProps {
  currentPlayer: Player;
  gameStatus: GameStatus;
}

// Board
interface BoardProps {
  board: Board;
  winningLine: number[] | null;
  onCellClick: (index: number) => void;
  disabled: boolean;
}

// Cell
interface CellProps {
  value: CellValue;
  index: number;
  isWinning: boolean;
  onClick: () => void;
  disabled: boolean;
}

// GameStatus
interface GameStatusProps {
  gameStatus: GameStatus;
  winner: Player | null;
}

// ResetButton
interface ResetButtonProps {
  onReset: () => void;
}
```

#### Deliverables

- [ ] All components rendering correctly
- [ ] Click handlers connected and working
- [ ] Basic playable game (unstyled)
- [ ] Game flow complete: play -> win/draw -> reset

---

### Phase 4: Visual Design

**Goal:** Implement the "elegant, fancy yet minimal" aesthetic

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T4.1 | Define color palette in variables.css | 3.1 | T1.3 | Cohesive palette with accent color |
| T4.2 | Define typography scale and font family | 3.1 | T1.3 | Clean sans-serif, proper hierarchy |
| T4.3 | Define spacing scale | 3.1 | T1.3 | Consistent 4px/8px base system |
| T4.4 | Style App layout (centering, background) | 3.1 | T4.1-T4.3 | Centered, full viewport, elegant bg |
| T4.5 | Style Header (title, turn indicator) | 3.1 | T4.1-T4.3 | Bold title, subtle indicator |
| T4.6 | Style Board (grid layout, separators) | 3.1 | T4.1-T4.3 | Elegant grid lines, proper sizing |
| T4.7 | Style Cell (hover states, mark appearance) | 3.1 | T4.6 | Hover feedback, elegant marks |
| T4.8 | Design X and O marks (elegant line weight) | 3.1 | T4.7 | Premium feel, consistent weight |
| T4.9 | Style winning cell highlight (glow/color) | 1.6 | T4.7 | Distinct, animated highlight |
| T4.10 | Style GameStatus (prominent announcement) | 2.1 | T4.1-T4.3 | Eye-catching, elegant |
| T4.11 | Style ResetButton (hover, focus states) | 2.2 | T4.1-T4.3 | Premium button with states |

#### Design Tokens (variables.css)

```css
:root {
  /* Color Palette - Sophisticated Dark Theme */
  --color-bg-primary: #0a0a0f;
  --color-bg-secondary: #12121a;
  --color-surface: #1a1a24;
  --color-border: #2a2a3a;
  --color-text-primary: #f0f0f5;
  --color-text-secondary: #8888a0;
  --color-accent: #6366f1;
  --color-accent-glow: rgba(99, 102, 241, 0.4);
  --color-x: #f472b6;
  --color-o: #22d3ee;
  --color-win-glow: rgba(250, 204, 21, 0.5);

  /* Typography */
  --font-family: 'Inter', system-ui, sans-serif;
  --font-size-xs: 0.75rem;
  --font-size-sm: 0.875rem;
  --font-size-base: 1rem;
  --font-size-lg: 1.25rem;
  --font-size-xl: 1.5rem;
  --font-size-2xl: 2rem;
  --font-size-3xl: 2.5rem;
  --font-weight-normal: 400;
  --font-weight-medium: 500;
  --font-weight-semibold: 600;
  --font-weight-bold: 700;

  /* Spacing */
  --spacing-1: 0.25rem;
  --spacing-2: 0.5rem;
  --spacing-3: 0.75rem;
  --spacing-4: 1rem;
  --spacing-6: 1.5rem;
  --spacing-8: 2rem;
  --spacing-12: 3rem;
  --spacing-16: 4rem;

  /* Borders */
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
  --radius-xl: 1rem;

  /* Shadows */
  --shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.3);
  --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.4);
  --shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.5);
  --shadow-glow: 0 0 20px var(--color-accent-glow);

  /* Transitions */
  --transition-fast: 150ms ease;
  --transition-normal: 250ms ease;
  --transition-slow: 350ms ease;
}
```

#### Deliverables

- [ ] Cohesive color palette applied
- [ ] Clean typography throughout
- [ ] Polished static appearance
- [ ] All components styled elegantly
- [ ] Hover and focus states implemented

---

### Phase 5: Animations

**Goal:** Add all Framer Motion animations for premium feel

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T5.1 | Add board entrance animation on load | 3.2 | T3.4 | Board scales/fades in smoothly |
| T5.2 | Add mark placement animation (scale + fade) | 3.2 | T3.5 | Marks pop in with spring physics |
| T5.3 | Add winning line pulse/glow animation | 3.2 | T4.9 | Winning cells glow with pulse |
| T5.4 | Add GameStatus AnimatePresence (enter/exit) | 3.2 | T3.6 | Status slides/scales in/out |
| T5.5 | Add turn indicator transition | 3.2 | T3.3 | Smooth text/color transition |
| T5.6 | Add ResetButton hover/tap animation | 3.2 | T3.7 | Scale on hover, press feedback |
| T5.7 | Add board reset/clear animation | 3.2 | T2.5 | Marks animate out before reset |
| T5.8 | Fine-tune all easing and timing | 3.2 | T5.1-T5.7 | 60fps, premium feel |

#### Animation Specifications

**Mark Placement (T5.2):**
```typescript
const markVariants = {
  hidden: { scale: 0, opacity: 0 },
  visible: {
    scale: 1,
    opacity: 1,
    transition: {
      type: "spring",
      stiffness: 300,
      damping: 20
    }
  }
};
```

**Winning Cell Glow (T5.3):**
```typescript
const winningVariants = {
  initial: { boxShadow: "0 0 0 rgba(250, 204, 21, 0)" },
  winning: {
    boxShadow: [
      "0 0 0 rgba(250, 204, 21, 0)",
      "0 0 30px rgba(250, 204, 21, 0.6)",
      "0 0 15px rgba(250, 204, 21, 0.4)"
    ],
    transition: {
      duration: 1.5,
      repeat: Infinity,
      repeatType: "reverse"
    }
  }
};
```

**Game Status (T5.4):**
```typescript
const statusVariants = {
  hidden: { opacity: 0, scale: 0.8, y: 20 },
  visible: {
    opacity: 1,
    scale: 1,
    y: 0,
    transition: {
      type: "spring",
      stiffness: 400,
      damping: 25
    }
  },
  exit: {
    opacity: 0,
    scale: 0.8,
    transition: { duration: 0.2 }
  }
};
```

#### Deliverables

- [ ] All animations implemented
- [ ] 60fps performance verified in DevTools
- [ ] Premium, polished feel achieved
- [ ] No animation jank or stuttering

---

### Phase 6: Accessibility and Polish

**Goal:** Ensure keyboard accessibility and final quality review

#### Tasks

| Task ID | Description | Story | Depends On | Acceptance Criteria |
|---------|-------------|-------|------------|---------------------|
| T6.1 | Add tabIndex to cells and button | 3.3 | T3.5, T3.7 | All interactive elements focusable |
| T6.2 | Add keyboard event handlers (Enter/Space) | 3.3 | T6.1 | Can play entire game with keyboard |
| T6.3 | Style custom focus indicators | 3.3 | T6.1, T4.7 | Visible, elegant focus rings |
| T6.4 | Test tab navigation flow | 3.3 | T6.1-T6.3 | Logical, intuitive tab order |
| T6.5 | Cross-browser testing | QA | T5.8 | Works in Chrome, Firefox, Safari, Edge |
| T6.6 | Performance audit | QA | T5.8 | Lighthouse 90+, 60fps confirmed |
| T6.7 | Final visual review and adjustments | QA | T4.11, T5.8 | Meets "elegant" quality bar |

#### Keyboard Accessibility Implementation

```typescript
// Cell component keyboard handler
const handleKeyDown = (e: React.KeyboardEvent) => {
  if (e.key === 'Enter' || e.key === ' ') {
    e.preventDefault();
    onClick();
  }
};

// Cell component JSX
<motion.button
  className={styles.cell}
  onClick={onClick}
  onKeyDown={handleKeyDown}
  tabIndex={disabled ? -1 : 0}
  aria-label={`Cell ${index + 1}, ${value || 'empty'}`}
  disabled={disabled}
>
  {/* ... */}
</motion.button>
```

#### Focus Indicator Styling

```css
.cell:focus-visible {
  outline: none;
  box-shadow: 0 0 0 3px var(--color-accent-glow);
}

.resetButton:focus-visible {
  outline: none;
  box-shadow: 0 0 0 3px var(--color-accent-glow);
}
```

#### Deliverables

- [ ] Full keyboard navigation working
- [ ] Visible focus states matching design
- [ ] Cross-browser compatibility verified
- [ ] Performance targets met (60fps, Lighthouse 90+)
- [ ] Final quality bar achieved

---

## 4. Coding Standards

### TypeScript Conventions

```typescript
// Types in separate files under src/types/
// Use type instead of interface for simple types
export type Player = 'X' | 'O';

// Use interface for object shapes
export interface GameState {
  board: Board;
  currentPlayer: Player;
  // ...
}

// Use explicit return types on functions
export function checkWinner(board: Board): WinResult {
  // ...
}

// Use const assertions for constants
export const WIN_COMBINATIONS = [
  [0, 1, 2],
  // ...
] as const;
```

### React Component Patterns

```typescript
// Functional components with explicit types
interface CellProps {
  value: CellValue;
  onClick: () => void;
}

export function Cell({ value, onClick }: CellProps) {
  return (
    // JSX
  );
}

// Custom hooks prefixed with "use"
export function useGameLogic() {
  const [state, setState] = useState<GameState>(INITIAL_GAME_STATE);
  // ...
  return { ...state, handleCellClick, handleReset };
}

// Memoization only when needed (not by default)
// Prefer composition over complex prop drilling
```

### CSS Module Naming Conventions

```css
/* Component root class matches component name */
.cell { }
.board { }
.gameStatus { }

/* State modifiers with camelCase */
.cell.isWinning { }
.cell.isDisabled { }

/* Element parts with double underscore */
.cell__mark { }
.header__title { }

/* Use CSS custom properties from variables.css */
.cell {
  background-color: var(--color-surface);
  border-radius: var(--radius-md);
  transition: var(--transition-fast);
}
```

### Framer Motion Animation Patterns

```typescript
// Define variants objects outside component
const cellVariants = {
  initial: { scale: 0.9 },
  animate: { scale: 1 },
  hover: { scale: 1.02 },
  tap: { scale: 0.98 }
};

// Use motion components with variants
<motion.button
  variants={cellVariants}
  initial="initial"
  animate="animate"
  whileHover="hover"
  whileTap="tap"
>

// Use AnimatePresence for conditional rendering
<AnimatePresence mode="wait">
  {gameStatus !== 'playing' && (
    <motion.div
      key="status"
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
    >
```

### File/Folder Organization

```
src/
  components/           # React components (one folder per component)
    ComponentName/
      ComponentName.tsx       # Component implementation
      ComponentName.module.css # Component styles
      index.ts               # Optional barrel export
  types/                # TypeScript type definitions
  utils/                # Pure functions, helpers
  styles/               # Global styles, CSS variables
  main.tsx              # Application entry point
```

---

## 5. Quality Gates

### Code Review Checkpoints

| Checkpoint | When | Criteria |
|------------|------|----------|
| Phase 1 Complete | After T1.6 | Project structure matches architecture |
| Phase 2 Complete | After T2.7 | Game logic works correctly in isolation |
| Phase 3 Complete | After T3.8 | Functional game playable (unstyled OK) |
| Phase 4 Complete | After T4.11 | Visual design meets "elegant" standard |
| Phase 5 Complete | After T5.8 | All animations at 60fps |
| Phase 6 Complete | After T6.7 | All quality criteria pass |

### Testing Requirements

**Manual Testing Checklist:**

Core Gameplay:
- [ ] Board displays correctly (9 empty cells)
- [ ] X goes first
- [ ] Click places mark in empty cell
- [ ] Click on occupied cell does nothing
- [ ] Turn alternates correctly
- [ ] Horizontal wins detected (top, middle, bottom rows)
- [ ] Vertical wins detected (left, middle, right columns)
- [ ] Diagonal wins detected (both diagonals)
- [ ] Draw detected (full board, no winner)
- [ ] Clicks disabled after game ends

Game Flow:
- [ ] Winner displayed correctly ("X Wins!" / "O Wins!")
- [ ] Draw displayed correctly ("It's a Draw!")
- [ ] Winning cells highlighted
- [ ] Reset button clears board
- [ ] Reset button restores X as first player

Visual:
- [ ] All animations smooth (no jank)
- [ ] Hover states work
- [ ] Focus states visible
- [ ] Layout centered on all viewport sizes
- [ ] Typography consistent

Accessibility:
- [ ] Tab navigates through cells and button
- [ ] Enter/Space activates focused cell
- [ ] Focus indicators visible

### Performance Requirements

| Metric | Target | How to Verify |
|--------|--------|---------------|
| Animation FPS | 60fps | DevTools Performance tab |
| First Contentful Paint | <1.5s | Lighthouse |
| Time to Interactive | <2s | Lighthouse |
| Bundle Size | <100KB gzipped | Build output |
| Lighthouse Performance | 90+ | Lighthouse audit |

### Browser Compatibility

| Browser | Version | Priority |
|---------|---------|----------|
| Chrome | Latest | P0 |
| Firefox | Latest | P0 |
| Safari | Latest | P0 |
| Edge | Latest | P0 |
| Chrome Mobile | Latest | P1 |
| Safari iOS | Latest | P1 |

---

## 6. Integration Points

### Component Data Flow

```
useGameLogic (hook)
     |
     +-- board: Board
     +-- currentPlayer: Player
     +-- winner: Player | null
     +-- winningLine: number[] | null
     +-- gameStatus: GameStatus
     +-- handleCellClick: (index: number) => void
     +-- handleReset: () => void
           |
           v
      Game Component
           |
     +-----+-----+-----+-----+
     |     |     |     |     |
     v     v     v     v     v
  Header Board GameStatus ResetButton
              |
              v
          Cell (x9)
```

### Props Flow Documentation

**Game -> Header:**
- `currentPlayer: Player` - Which player's turn
- `gameStatus: GameStatus` - Playing, won, or draw

**Game -> Board:**
- `board: Board` - Current board state
- `winningLine: number[] | null` - Indices of winning cells
- `onCellClick: (index: number) => void` - Click handler
- `disabled: boolean` - Prevent clicks after game over

**Board -> Cell:**
- `value: CellValue` - X, O, or null
- `index: number` - Cell position (0-8)
- `isWinning: boolean` - Part of winning line
- `onClick: () => void` - Click handler (bound to index)
- `disabled: boolean` - Click prevention

**Game -> GameStatus:**
- `gameStatus: GameStatus` - Current game state
- `winner: Player | null` - Winning player

**Game -> ResetButton:**
- `onReset: () => void` - Reset handler

### State Management Patterns

**State Update Flow:**
1. User clicks Cell
2. Cell calls `onClick()` (passed from Board)
3. Board calls `onCellClick(index)` (passed from Game)
4. Game calls `handleCellClick(index)` from `useGameLogic`
5. Hook updates state via `setState`
6. React re-renders affected components
7. Framer Motion animates changes

**Reset Flow:**
1. User clicks ResetButton
2. ResetButton calls `onReset()`
3. Game calls `handleReset()` from `useGameLogic`
4. Hook resets to `INITIAL_GAME_STATE`
5. React re-renders all components
6. Animations play for cleared board

---

## 7. Risk Mitigation

### Known Technical Risks

| Risk | Likelihood | Impact | Mitigation | Fallback |
|------|------------|--------|------------|----------|
| Animation performance issues | Low | Medium | Use `will-change` CSS; test early on slow devices | Reduce animation complexity; use CSS transitions |
| Framer Motion learning curve | Low | Low | Well-documented library; use simple variants | Rely more on CSS transitions |
| CSS Module scoping issues | Low | Low | Follow naming conventions strictly | Use more specific selectors |
| Cross-browser animation differences | Medium | Low | Test Safari early (known FM quirks) | Add browser-specific CSS fixes |
| TypeScript strict mode errors | Low | Low | Fix incrementally; don't disable strict | Use type assertions sparingly |

### Fallback Approaches

**If Framer Motion causes issues:**
- Use CSS `@keyframes` for complex animations
- Use CSS `transition` for simple state changes
- Keep Framer Motion only for AnimatePresence (enter/exit)

**If performance targets not met:**
- Reduce animation complexity (simpler easing, shorter duration)
- Remove pulse animation on winning cells
- Use `transform` and `opacity` only (GPU-accelerated)
- Add `will-change` hints

**If design iteration takes too long:**
- Lock color palette by end of T4.1
- Use reference designs (Stripe, Linear aesthetic)
- Time-box design decisions to 30 minutes each

---

## 8. Task Assignments

Since this is a **frontend-only project**, all tasks are assigned to the **Frontend Developer**.

### Assignment Summary

| Developer | Phase | Tasks | Priority |
|-----------|-------|-------|----------|
| Frontend Dev | 1: Foundation | T1.1 - T1.6 | P0 |
| Frontend Dev | 2: Game Logic | T2.1 - T2.7 | P0 |
| Frontend Dev | 3: Components | T3.1 - T3.8 | P0 |
| Frontend Dev | 4: Visual Design | T4.1 - T4.11 | P0 |
| Frontend Dev | 5: Animations | T5.1 - T5.8 | P0 |
| Frontend Dev | 6: Accessibility | T6.1 - T6.7 | P0 (T6.1-T6.4), P1 (T6.5-T6.7) |

**Note:** Database Developer and Backend Developer have no assignments for this project.

---

## 9. Definition of Done

### Feature-Level Done

Each task is complete when:
- [ ] Code follows architecture specification
- [ ] TypeScript compiles without errors
- [ ] Component renders correctly
- [ ] No console errors or warnings
- [ ] Code follows naming conventions
- [ ] CSS uses design tokens from variables.css

### Phase-Level Done

Each phase is complete when:
- [ ] All phase tasks complete
- [ ] Phase deliverables verified
- [ ] No regressions in prior phases
- [ ] Ready for next phase

### Project Done

The MVP is complete when:
- [ ] All 42 tasks complete
- [ ] All 10 P0 features functional
- [ ] All 10 user stories pass acceptance criteria
- [ ] All P1 features (keyboard accessibility) implemented
- [ ] 60fps animation performance verified
- [ ] Cross-browser testing passed
- [ ] Lighthouse score 90+
- [ ] "Elegant, fancy yet minimal" aesthetic achieved
- [ ] Code structure matches architecture exactly

### Quality Bar

Final checkpoint: **"Would someone looking at this think 'this team knows what they are doing'?"**

---

## 10. Appendix

### Complete File Structure

```
output/tic-tac-toe/
  src/
    components/
      App/
        App.tsx
        App.module.css
      Game/
        Game.tsx
        Game.module.css
        useGameLogic.ts
      Board/
        Board.tsx
        Board.module.css
      Cell/
        Cell.tsx
        Cell.module.css
      Header/
        Header.tsx
        Header.module.css
      GameStatus/
        GameStatus.tsx
        GameStatus.module.css
      ResetButton/
        ResetButton.tsx
        ResetButton.module.css
    types/
      game.ts
    utils/
      constants.ts
      gameLogic.ts
    styles/
      variables.css
      global.css
    main.tsx
  public/
    favicon.svg
  index.html
  package.json
  tsconfig.json
  vite.config.ts
```

### Dependencies

```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "framer-motion": "^10.16.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.3.0",
    "vite": "^5.0.0"
  }
}
```

### Critical Path

```
T1.1 -> T1.2 -> T1.5 -> T1.6 -> T2.1 -> T2.3 -> T3.2 -> T3.4 -> T3.5 -> T4.7 -> T5.2 -> T5.8 -> T6.7
```

**Critical Path Length:** 13 tasks

---

## Summary

This implementation plan transforms the 6 phases and 42 tasks from the Project Planner into actionable developer work. All work is assigned to the Frontend Developer, as this is a client-side only application.

**Key Points:**
- Frontend-only architecture (no backend/database)
- React 18 + TypeScript + Vite + CSS Modules + Framer Motion
- 6 phases: Foundation -> Logic -> Components -> Design -> Animation -> Polish
- 42 total tasks across all phases
- "Elegant, fancy yet minimal" aesthetic is non-negotiable
- 60fps animations required
- Keyboard accessibility included

**Next Step:** Run `/ts-project:test-plan` for QA to create the test strategy.

---

*Document created by Principal Developer*
*Date: 2025-12-17*
