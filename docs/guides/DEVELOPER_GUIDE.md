# Developer Guide

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Getting Started](#1-getting-started)
2. [Development Workflow](#2-development-workflow)
3. [Project Structure](#3-project-structure)
4. [Coding Standards](#4-coding-standards)
5. [Component Development](#5-component-development)
6. [Styling Guidelines](#6-styling-guidelines)
7. [Testing](#7-testing)
8. [Debugging](#8-debugging)
9. [Contributing](#9-contributing)

---

## 1. Getting Started

### 1.1 Prerequisites

Before you begin, ensure you have:

- **Node.js 18+** - [Download](https://nodejs.org/)
- **npm 8+** - Included with Node.js
- **Git** - [Download](https://git-scm.com/)
- **Code Editor** - VS Code recommended

### 1.2 Clone and Install

```bash
# Clone the repository
git clone <repository-url>
cd tic-tac-toe

# Install dependencies
npm install
```

### 1.3 Start Development Server

```bash
npm run dev
```

The application opens at `http://localhost:5173` with hot module replacement enabled.

### 1.4 Recommended VS Code Extensions

| Extension | Purpose |
|-----------|---------|
| ESLint | JavaScript/TypeScript linting |
| Prettier | Code formatting |
| TypeScript Vue Plugin (Volar) | Improved TypeScript support |
| CSS Modules | CSS Modules IntelliSense |

---

## 2. Development Workflow

### 2.1 Available Scripts

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview

# Run linter
npm run lint
```

### 2.2 Development Cycle

1. **Create a branch** from main
2. **Make changes** with dev server running
3. **Test locally** in the browser
4. **Run linter** before committing
5. **Build** to verify production build works
6. **Create pull request** for review

### 2.3 Hot Module Replacement

Vite provides fast HMR:
- Component changes reflect instantly
- CSS changes apply without refresh
- State is preserved when possible

---

## 3. Project Structure

### 3.1 Directory Overview

```
tic-tac-toe/
|-- src/                    # Source code
|   |-- components/         # React components
|   |-- utils/              # Utility functions
|   |-- types/              # TypeScript types
|   |-- styles/             # Global styles
|   |-- main.tsx            # Application entry
|-- public/                 # Static assets
|-- dist/                   # Build output (generated)
|-- docs/                   # Documentation
|-- package.json            # Dependencies and scripts
|-- tsconfig.json           # TypeScript config
|-- vite.config.ts          # Vite config
```

### 3.2 Component Structure

Each component follows this pattern:

```
ComponentName/
|-- ComponentName.tsx       # React component
|-- ComponentName.module.css # Scoped styles
|-- useComponentLogic.ts    # Custom hook (if needed)
|-- ComponentName.test.tsx  # Tests (future)
```

### 3.3 Key Files

| File | Purpose |
|------|---------|
| `src/main.tsx` | Application entry point |
| `src/types/game.ts` | TypeScript type definitions |
| `src/utils/gameLogic.ts` | Pure game logic functions |
| `src/utils/constants.ts` | Game constants |
| `src/styles/variables.css` | CSS design tokens |
| `src/styles/global.css` | Global styles and reset |

---

## 4. Coding Standards

### 4.1 TypeScript Guidelines

**Use explicit types for props:**
```typescript
// Good
interface CellProps {
  value: CellValue;
  index: number;
  onClick: () => void;
}

function Cell({ value, index, onClick }: CellProps) { ... }

// Avoid
function Cell(props: any) { ... }
```

**Use type imports:**
```typescript
// Good
import type { Player, GameStatus } from '../types/game';

// Avoid
import { Player, GameStatus } from '../types/game';
```

**Prefer types over interfaces for unions:**
```typescript
// Type for unions
type Player = 'X' | 'O';

// Interface for objects
interface GameState {
  board: Board;
  currentPlayer: Player;
}
```

### 4.2 React Guidelines

**Use functional components only:**
```typescript
// Good
function Game() {
  return <div>...</div>;
}

// Avoid
class Game extends React.Component { ... }
```

**Use hooks for state and effects:**
```typescript
// Good
const [state, setState] = useState(initialState);

// Good - custom hook
const { board, handleClick } = useGameLogic();
```

**Memoize callbacks passed to children:**
```typescript
// Good
const handleCellClick = useCallback((index: number) => {
  // handler logic
}, [dependencies]);

// Avoid (creates new function each render)
const handleCellClick = (index: number) => { ... };
```

### 4.3 Naming Conventions

| Type | Convention | Example |
|------|------------|---------|
| Components | PascalCase | `GameStatus`, `ResetButton` |
| Functions | camelCase | `handleClick`, `checkWinner` |
| Hooks | camelCase with "use" | `useGameLogic` |
| Constants | UPPER_SNAKE_CASE | `WIN_COMBINATIONS` |
| Types | PascalCase | `GameState`, `Player` |
| CSS Classes | camelCase | `.gameBoard`, `.cellContent` |
| Files | PascalCase (components), camelCase (utils) | `Game.tsx`, `gameLogic.ts` |

### 4.4 File Organization

**Imports order:**
```typescript
// 1. React/library imports
import { useState, useCallback } from 'react';
import { motion } from 'framer-motion';

// 2. Type imports
import type { GameState } from '../types/game';

// 3. Local imports
import { checkWinner } from '../utils/gameLogic';

// 4. Styles
import styles from './Game.module.css';
```

---

## 5. Component Development

### 5.1 Creating a New Component

1. **Create folder:** `src/components/NewComponent/`
2. **Create component file:** `NewComponent.tsx`
3. **Create styles:** `NewComponent.module.css`
4. **Export component**

**Template:**
```typescript
// NewComponent.tsx
import styles from './NewComponent.module.css';

interface NewComponentProps {
  // Define props
}

function NewComponent({ ...props }: NewComponentProps) {
  return (
    <div className={styles.container}>
      {/* Component content */}
    </div>
  );
}

export default NewComponent;
```

### 5.2 Adding Animations

Use Framer Motion for animations:

```typescript
import { motion } from 'framer-motion';

const variants = {
  hidden: { opacity: 0 },
  visible: { opacity: 1 },
};

function AnimatedComponent() {
  return (
    <motion.div
      variants={variants}
      initial="hidden"
      animate="visible"
    >
      Content
    </motion.div>
  );
}
```

### 5.3 Component Props Pattern

**Define interface above component:**
```typescript
interface ButtonProps {
  label: string;
  onClick: () => void;
  disabled?: boolean;
}

function Button({ label, onClick, disabled = false }: ButtonProps) {
  return (
    <button onClick={onClick} disabled={disabled}>
      {label}
    </button>
  );
}
```

---

## 6. Styling Guidelines

### 6.1 CSS Modules

All component styles use CSS Modules:

```typescript
import styles from './Component.module.css';

<div className={styles.container}>
  <span className={styles.label}>Text</span>
</div>
```

### 6.2 CSS Custom Properties

Use design tokens from `variables.css`:

```css
.button {
  background: var(--color-accent);
  padding: var(--spacing-4);
  border-radius: var(--radius-lg);
  font-size: var(--font-size-base);
}
```

### 6.3 Available Design Tokens

**Colors:**
- `--color-bg-primary`, `--color-bg-secondary`
- `--color-surface`, `--color-surface-hover`
- `--color-text-primary`, `--color-text-secondary`
- `--color-accent`, `--color-x`, `--color-o`

**Spacing:**
- `--spacing-1` through `--spacing-20`

**Typography:**
- `--font-size-xs` through `--font-size-4xl`
- `--font-weight-normal`, `--font-weight-bold`

**Effects:**
- `--radius-sm` through `--radius-full`
- `--shadow-sm` through `--shadow-xl`
- `--transition-fast`, `--transition-normal`

### 6.4 Responsive Design

Use mobile-first approach with media queries:

```css
.component {
  /* Mobile styles first */
  padding: var(--spacing-4);
}

@media (min-width: 768px) {
  .component {
    /* Tablet and up */
    padding: var(--spacing-8);
  }
}
```

---

## 7. Testing

### 7.1 Testing Strategy

| Level | Tool | Coverage |
|-------|------|----------|
| Unit | Vitest (future) | Utility functions |
| Component | React Testing Library (future) | Components |
| E2E | Playwright (future) | User flows |

### 7.2 Manual Testing Checklist

Before committing, verify:

- [ ] Game loads without errors
- [ ] X can place marks
- [ ] O can place marks
- [ ] Turns alternate correctly
- [ ] Win detection works (all 8 combinations)
- [ ] Draw detection works
- [ ] Reset button clears the board
- [ ] Animations play smoothly
- [ ] Keyboard navigation works
- [ ] Mobile responsive layout works

### 7.3 Browser Testing

Test in:
- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)
- Mobile browsers

---

## 8. Debugging

### 8.1 React Developer Tools

Install the [React DevTools](https://react.dev/learn/react-developer-tools) browser extension to:
- Inspect component hierarchy
- View props and state
- Profile performance

### 8.2 Vite Debug Mode

```bash
# Enable verbose logging
DEBUG=vite:* npm run dev
```

### 8.3 Common Issues

**Component not re-rendering:**
- Check if state is being updated immutably
- Verify useCallback dependencies

**Styles not applying:**
- Ensure CSS Module import is correct
- Check class name matches CSS file

**TypeScript errors:**
- Run `npm run lint` for detailed errors
- Check type imports

**Animation issues:**
- Verify Framer Motion variants are correct
- Check AnimatePresence usage for exit animations

---

## 9. Contributing

### 9.1 Pull Request Process

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Make changes and test thoroughly
4. Run linter: `npm run lint`
5. Build: `npm run build`
6. Commit with clear message
7. Push and create pull request

### 9.2 Commit Message Format

```
type: brief description

[optional body]
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `style`: Style/UI changes
- `refactor`: Code refactoring
- `docs`: Documentation
- `chore`: Build/config changes

**Examples:**
```
feat: add sound effects for moves
fix: correct win detection for diagonal
style: improve button hover animation
docs: update deployment guide
```

### 9.3 Code Review Checklist

Reviewers will check:
- [ ] Code follows project conventions
- [ ] TypeScript types are correct
- [ ] No console.log statements
- [ ] Accessibility maintained
- [ ] Animations are smooth
- [ ] Mobile responsive
- [ ] Build succeeds

---

## 10. Quick Reference

### Development Commands

```bash
npm run dev       # Start dev server
npm run build     # Production build
npm run preview   # Preview build
npm run lint      # Run linter
```

### Key Directories

| Directory | Contents |
|-----------|----------|
| `src/components/` | React components |
| `src/utils/` | Pure functions |
| `src/types/` | TypeScript types |
| `src/styles/` | Global styles |

### Useful Links

- [React Documentation](https://react.dev/)
- [TypeScript Documentation](https://www.typescriptlang.org/)
- [Vite Documentation](https://vitejs.dev/)
- [Framer Motion Documentation](https://www.framer.com/motion/)
- [CSS Modules](https://github.com/css-modules/css-modules)
