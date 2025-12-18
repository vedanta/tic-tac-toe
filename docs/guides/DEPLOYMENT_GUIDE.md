# Deployment Guide

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Overview](#1-overview)
2. [Prerequisites](#2-prerequisites)
3. [Local Development](#3-local-development)
4. [Production Build](#4-production-build)
5. [Deployment Options](#5-deployment-options)
6. [Environment Configuration](#6-environment-configuration)
7. [Troubleshooting](#7-troubleshooting)

---

## 1. Overview

Tic-Tac-Toe is a static single-page application (SPA). The deployment process involves:

1. Building the application into static files
2. Uploading those files to a static hosting service
3. Serving via CDN with HTTPS

**No server-side runtime is required** - the application runs entirely in the browser.

### Deployment Outputs

| File | Size (approx) | Purpose |
|------|---------------|---------|
| index.html | 1 KB | Entry point |
| assets/index-*.js | 50-80 KB | Application code |
| assets/index-*.css | 5-10 KB | Styles |
| favicon.svg | 1 KB | Browser icon |

---

## 2. Prerequisites

### 2.1 Required Tools

| Tool | Version | Purpose |
|------|---------|---------|
| Node.js | 18.x or later | JavaScript runtime |
| npm | 8.x or later | Package manager |
| Git | Any recent | Version control |

### 2.2 Verify Installation

```bash
# Check Node.js version
node --version
# Expected: v18.x.x or higher

# Check npm version
npm --version
# Expected: 8.x.x or higher

# Check Git version
git --version
# Expected: git version 2.x.x
```

### 2.3 Optional Tools

| Tool | Purpose |
|------|---------|
| Vercel CLI | Direct deployment to Vercel |
| Netlify CLI | Direct deployment to Netlify |
| GitHub CLI | Repository and Actions management |

---

## 3. Local Development

### 3.1 Initial Setup

```bash
# Clone the repository
git clone <repository-url>
cd tic-tac-toe

# Install dependencies
npm install

# Start development server
npm run dev
```

### 3.2 Development Server

The development server starts at `http://localhost:5173` by default.

**Features:**
- Hot Module Replacement (HMR)
- Fast refresh for React components
- Source maps for debugging
- TypeScript compilation

### 3.3 Development Commands

| Command | Description |
|---------|-------------|
| `npm run dev` | Start development server |
| `npm run build` | Create production build |
| `npm run preview` | Preview production build locally |
| `npm run lint` | Run ESLint |

---

## 4. Production Build

### 4.1 Build Process

```bash
# Create production build
npm run build
```

This command:
1. Compiles TypeScript to JavaScript
2. Bundles all modules with Vite
3. Minifies JavaScript and CSS
4. Generates hashed filenames for caching
5. Outputs to the `dist/` directory

### 4.2 Build Output

```
dist/
|-- index.html              # Main HTML file
|-- assets/
|   |-- index-[hash].js     # Bundled JavaScript
|   |-- index-[hash].css    # Bundled CSS
|-- favicon.svg             # Application icon
```

### 4.3 Preview Production Build

```bash
# Start preview server
npm run preview
```

Opens at `http://localhost:4173` to test the production build locally.

---

## 5. Deployment Options

### 5.1 Vercel (Recommended)

**Automatic Deployment:**

1. Push code to GitHub
2. Connect repository to Vercel at [vercel.com](https://vercel.com)
3. Vercel auto-detects Vite configuration
4. Deploys on every push to main

**Manual Deployment:**

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel

# Production deployment
vercel --prod
```

**Configuration (optional):** `vercel.json`
```json
{
  "buildCommand": "npm run build",
  "outputDirectory": "dist",
  "framework": "vite"
}
```

### 5.2 Netlify

**Automatic Deployment:**

1. Push code to GitHub
2. Connect repository to Netlify at [netlify.com](https://www.netlify.com)
3. Set build command: `npm run build`
4. Set publish directory: `dist`
5. Deploys on every push to main

**Manual Deployment:**

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
netlify deploy

# Production deployment
netlify deploy --prod
```

**Configuration:** `netlify.toml`
```toml
[build]
  command = "npm run build"
  publish = "dist"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

### 5.3 GitHub Pages

**Workflow Setup:**

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Build
        run: npm run build

      - name: Deploy to GitHub Pages
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./dist
```

**Vite Configuration for GitHub Pages:**

Update `vite.config.ts`:
```typescript
export default defineConfig({
  plugins: [react()],
  base: '/tic-tac-toe/', // Set to repository name
});
```

### 5.4 Cloudflare Pages

1. Connect repository at [pages.cloudflare.com](https://pages.cloudflare.com)
2. Set build command: `npm run build`
3. Set build output directory: `dist`
4. Deploy

### 5.5 Self-Hosted (Nginx)

**Build and copy files:**
```bash
npm run build
scp -r dist/* user@server:/var/www/tic-tac-toe/
```

**Nginx configuration:**
```nginx
server {
    listen 80;
    server_name tic-tac-toe.example.com;
    root /var/www/tic-tac-toe;
    index index.html;

    # Enable gzip compression
    gzip on;
    gzip_types text/plain text/css application/javascript;

    # Cache static assets
    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

## 6. Environment Configuration

### 6.1 Environment Variables

Tic-Tac-Toe does not require any environment variables. The application is fully self-contained.

If future features require configuration:

```bash
# .env.local (not committed)
VITE_API_URL=https://api.example.com

# .env.production
VITE_API_URL=https://api.production.com
```

Access in code:
```typescript
const apiUrl = import.meta.env.VITE_API_URL;
```

### 6.2 Base URL Configuration

For deployment to a subdirectory:

```typescript
// vite.config.ts
export default defineConfig({
  plugins: [react()],
  base: '/subdirectory/',
});
```

---

## 7. Troubleshooting

### 7.1 Common Build Issues

**TypeScript Errors:**
```bash
# Error: Type errors in build
# Solution: Fix TypeScript errors before building
npm run lint
```

**Missing Dependencies:**
```bash
# Error: Cannot find module 'xxx'
# Solution: Reinstall dependencies
rm -rf node_modules
npm install
```

**Out of Memory:**
```bash
# Error: JavaScript heap out of memory
# Solution: Increase Node.js memory
NODE_OPTIONS="--max-old-space-size=4096" npm run build
```

### 7.2 Deployment Issues

**404 on Refresh (SPA):**
- Ensure hosting is configured for SPA fallback
- All routes should return `index.html`
- See Netlify/Nginx configurations above

**Assets Not Loading:**
- Check `base` in `vite.config.ts`
- Verify asset paths in built `index.html`
- Ensure assets are being served from correct directory

**CORS Errors:**
- Not applicable for this static application
- No external API calls

### 7.3 Performance Issues

**Large Bundle Size:**
```bash
# Analyze bundle
npm run build
# Check dist/assets/ for file sizes
```

**Slow Loading:**
- Ensure CDN is properly configured
- Check compression is enabled
- Verify caching headers

### 7.4 Rollback Procedure

**Vercel/Netlify:**
- Use dashboard to select previous deployment
- Click "Promote to Production"

**GitHub Pages:**
- Revert commit and push
- Or manually redeploy previous tag

---

## 8. Deployment Checklist

Before deploying to production:

- [ ] All tests pass locally
- [ ] `npm run build` succeeds without errors
- [ ] `npm run lint` shows no warnings
- [ ] Production build previewed locally (`npm run preview`)
- [ ] Base URL configured correctly (if not root)
- [ ] Favicon displays correctly
- [ ] All animations run smoothly
- [ ] Game is playable end-to-end
- [ ] Mobile responsive design verified

---

## 9. Quick Reference

### Deploy to Vercel (Recommended)

```bash
# One-time setup
npm install -g vercel

# Deploy
vercel --prod
```

### Deploy to Netlify

```bash
# One-time setup
npm install -g netlify-cli

# Deploy
netlify deploy --prod
```

### Manual Static Hosting

```bash
# Build
npm run build

# Upload contents of dist/ to your hosting
```
