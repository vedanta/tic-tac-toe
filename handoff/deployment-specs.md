# Deployment Specifications

## Application Type

Static website (React Single Page Application)

---

## Build Information

| Item | Value |
|------|-------|
| Framework | React 18 |
| Build Tool | Vite |
| Language | TypeScript |
| Styling | CSS Modules |
| Bundle Size (gzipped) | 82KB |

---

## Build Command

```bash
npm run build
```

---

## Output Directory

```
dist/
```

The build produces static files in the `dist/` directory:
- `index.html` - Entry point
- `assets/` - JavaScript and CSS bundles

---

## Environment Variables

**None required** - This is a frontend-only application with no backend dependencies.

---

## Deployment Options

### Option 1: Vercel (Recommended)

Zero configuration deployment for Vite projects.

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel
```

Or connect GitHub repository for automatic deployments.

### Option 2: Netlify

Zero configuration deployment for Vite projects.

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
netlify deploy --prod
```

Or connect GitHub repository for automatic deployments.

### Option 3: Docker

Dockerfile and docker-compose.yml are provided.

```bash
# Build and run
docker-compose up --build

# Access at http://localhost:80
```

**Docker Stack:**
- Node.js 20 Alpine (build stage)
- nginx Alpine (production stage)

### Option 4: GitHub Pages

May require base path configuration in `vite.config.ts`:

```typescript
export default defineConfig({
  base: '/repository-name/',
  // ... other config
})
```

---

## Server Requirements

**Static Hosting Only**

No server-side runtime required. Any static file server will work:
- CDN edge servers
- nginx
- Apache
- Node.js static server
- Cloud storage (S3, GCS, Azure Blob)

---

## HTTPS

HTTPS is recommended for production. All recommended hosting providers (Vercel, Netlify) provide automatic HTTPS certificates.

---

## Caching Strategy

Recommended cache headers:
- `index.html`: No cache (or short TTL)
- `assets/*`: Long-term cache (hashed filenames)

The build output uses content-hashed filenames for optimal caching.

---

## CDN Configuration

No special CDN configuration required. Static files can be served from any CDN edge location.

---

## Monitoring

For production monitoring, consider:
- Error tracking (Sentry, LogRocket)
- Analytics (Google Analytics, Plausible)
- Performance monitoring (Web Vitals)

These are optional and not required for basic deployment.
