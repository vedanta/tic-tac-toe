# Contributing to Tic-Tac-Toe

Thank you for your interest in contributing to this project! This document provides guidelines for contributing.

---

## Table of Contents

1. [Code of Conduct](#code-of-conduct)
2. [Getting Started](#getting-started)
3. [Development Workflow](#development-workflow)
4. [Pull Request Process](#pull-request-process)
5. [Coding Standards](#coding-standards)
6. [Commit Messages](#commit-messages)
7. [Reporting Issues](#reporting-issues)

---

## Code of Conduct

By participating in this project, you agree to maintain a respectful and inclusive environment. Please:

- Be respectful of differing viewpoints
- Accept constructive criticism gracefully
- Focus on what is best for the project
- Show empathy towards other contributors

---

## Getting Started

### Prerequisites

- Node.js 18 or later
- npm 8 or later
- Git

### Setup

1. **Fork the repository** on GitHub

2. **Clone your fork**
   ```bash
   git clone https://github.com/YOUR_USERNAME/tic-tac-toe.git
   cd tic-tac-toe
   ```

3. **Install dependencies**
   ```bash
   npm install
   ```

4. **Start development server**
   ```bash
   npm run dev
   ```

5. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

---

## Development Workflow

### 1. Pick an Issue

- Look for issues labeled `good first issue` or `help wanted`
- Comment on the issue to let others know you are working on it
- If no issue exists, create one describing your proposed change

### 2. Write Code

- Follow the [Coding Standards](#coding-standards)
- Write clear, self-documenting code
- Add comments for complex logic

### 3. Test Your Changes

Before submitting:

```bash
# Run linter
npm run lint

# Build for production
npm run build

# Preview the build
npm run preview
```

Manual testing checklist:
- [ ] Game loads without errors
- [ ] All game functions work correctly
- [ ] Animations play smoothly
- [ ] Keyboard navigation works
- [ ] No console errors

### 4. Submit Pull Request

- Push your branch to your fork
- Open a pull request against the `main` branch
- Fill out the PR template
- Wait for review

---

## Pull Request Process

### Before Submitting

1. **Ensure your code is ready**
   - All tests pass
   - Linter shows no errors
   - Build succeeds

2. **Update documentation** if needed
   - README.md for feature changes
   - API documentation for new components
   - User guide for UX changes

3. **Keep it focused**
   - One feature or fix per PR
   - Small, reviewable changes

### PR Template

When opening a PR, include:

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactoring
- [ ] Other (please describe)

## Testing Done
- [ ] Linter passes
- [ ] Build succeeds
- [ ] Manual testing complete

## Screenshots (if applicable)
[Add screenshots for UI changes]
```

### Review Process

1. A maintainer will review your PR
2. Address any requested changes
3. Once approved, your PR will be merged

---

## Coding Standards

### TypeScript

```typescript
// Use explicit types
interface Props {
  value: string;
  onChange: (value: string) => void;
}

// Use type imports
import type { Player, GameState } from '../types/game';

// Avoid 'any'
// BAD: function process(data: any) { }
// GOOD: function process(data: GameState) { }
```

### React Components

```typescript
// Use functional components
function MyComponent({ prop }: Props) {
  return <div>{prop}</div>;
}

// Use hooks for state and effects
const [state, setState] = useState(initial);

// Memoize callbacks passed to children
const handleClick = useCallback(() => {
  // handler
}, [dependencies]);
```

### File Naming

| Type | Convention | Example |
|------|------------|---------|
| Components | PascalCase | `GameBoard.tsx` |
| Utilities | camelCase | `gameLogic.ts` |
| Types | camelCase | `game.ts` |
| CSS Modules | kebab-case | `game-board.module.css` |

### CSS

```css
/* Use CSS custom properties */
.button {
  background: var(--color-accent);
  padding: var(--spacing-4);
}

/* Mobile-first responsive design */
.component {
  padding: 1rem;
}

@media (min-width: 768px) {
  .component {
    padding: 2rem;
  }
}
```

---

## Commit Messages

Use conventional commit format:

```
type: brief description

[optional body]
```

### Types

| Type | Description |
|------|-------------|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `style` | Code style/formatting |
| `refactor` | Code refactoring |
| `test` | Adding tests |
| `chore` | Build/config changes |

### Examples

```
feat: add sound effects for game actions

fix: correct win detection for diagonal

docs: update README with new features

style: format code with prettier

refactor: extract game logic to custom hook

chore: update dependencies
```

### Guidelines

- Use present tense ("add feature" not "added feature")
- Use imperative mood ("move cursor" not "moves cursor")
- Keep first line under 72 characters
- Reference issues when applicable (`fixes #123`)

---

## Reporting Issues

### Bug Reports

When reporting bugs, include:

1. **Description** - Clear description of the bug
2. **Steps to Reproduce** - How to trigger the bug
3. **Expected Behavior** - What should happen
4. **Actual Behavior** - What actually happens
5. **Environment** - Browser, OS, device
6. **Screenshots** - If applicable

### Feature Requests

When requesting features, include:

1. **Problem** - What problem does this solve?
2. **Solution** - Your proposed solution
3. **Alternatives** - Other solutions you considered
4. **Context** - Any additional context

### Issue Labels

| Label | Description |
|-------|-------------|
| `bug` | Something is not working |
| `enhancement` | New feature request |
| `documentation` | Documentation improvement |
| `good first issue` | Good for newcomers |
| `help wanted` | Looking for contributors |

---

## Questions?

If you have questions about contributing:

1. Check existing issues and discussions
2. Read the documentation in `/docs`
3. Open a new issue with your question

---

## Thank You!

Thank you for taking the time to contribute. Your efforts help make this project better for everyone!
