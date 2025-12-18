# Environment Configuration

## Development Environment

### Prerequisites

- Node.js 18+ (recommended: 20 LTS)
- npm 9+

### Setup

```bash
# Install dependencies
npm install

# Start development server
npm run dev
```

### Development Server

| Item | Value |
|------|-------|
| URL | http://localhost:5173 |
| Hot Reload | Enabled |
| Source Maps | Enabled |

---

## Production Build

### Build Command

```bash
npm run build
```

### Output

| Item | Value |
|------|-------|
| Directory | dist/ |
| Bundle Size | 82KB (gzipped) |
| Source Maps | Disabled |

### Preview Production Build

```bash
npm run preview
```

Serves the production build locally at http://localhost:4173

---

## Environment Variables

### Required Variables

**None** - This is a frontend-only application with no external dependencies.

### Optional Variables

See `.env.example` for optional configuration:

```bash
# Node environment
NODE_ENV=development

# Vite port (optional)
VITE_PORT=5173
```

---

## Docker Environment

### Build

```bash
docker build -t tic-tac-toe .
```

### Run

```bash
docker run -p 80:80 tic-tac-toe
```

### Docker Compose

```bash
docker-compose up --build
```

| Item | Value |
|------|-------|
| Port | 80 |
| Container | Node.js 20 build + nginx Alpine |

---

## Browser Support

| Browser | Minimum Version |
|---------|-----------------|
| Chrome | 88+ |
| Firefox | 78+ |
| Safari | 14+ |
| Edge | 88+ |

ES6+ features are used. Internet Explorer is not supported.

---

## TypeScript Configuration

- Strict mode enabled
- ES2020 target
- ESNext module resolution

See `tsconfig.json` for full configuration.

---

## Vite Configuration

See `vite.config.ts`:

```typescript
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
})
```

---

## Dependencies

### Runtime Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| react | ^18.x | UI framework |
| react-dom | ^18.x | React DOM renderer |
| framer-motion | ^10.x | Animations |

### Development Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| typescript | ^5.x | Type checking |
| vite | ^5.x | Build tool |
| @vitejs/plugin-react | ^4.x | React plugin |
| @types/react | ^18.x | React type definitions |
| @types/react-dom | ^18.x | React DOM type definitions |
