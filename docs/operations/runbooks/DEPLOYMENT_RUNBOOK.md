# Deployment Runbook

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Pre-Deployment Checklist](#1-pre-deployment-checklist)
2. [Deployment Procedures](#2-deployment-procedures)
3. [Post-Deployment Verification](#3-post-deployment-verification)
4. [Rollback Procedures](#4-rollback-procedures)
5. [Emergency Procedures](#5-emergency-procedures)

---

## 1. Pre-Deployment Checklist

### 1.1 Code Verification

Before deploying, ensure:

- [ ] All changes are committed to the repository
- [ ] Branch is up to date with main/master
- [ ] No merge conflicts exist
- [ ] Code has been reviewed (if applicable)

### 1.2 Build Verification

```bash
# Clean install dependencies
rm -rf node_modules
npm install

# Run linter
npm run lint
# Expected: No errors or warnings

# Create production build
npm run build
# Expected: Build completes successfully

# Preview production build
npm run preview
# Expected: Site loads and functions correctly
```

### 1.3 Functional Verification

Test in the preview build:

- [ ] Game board displays correctly
- [ ] X can place marks
- [ ] O can place marks
- [ ] Win detection works (test at least 2 combinations)
- [ ] Draw detection works
- [ ] Reset button clears the board
- [ ] Animations play smoothly
- [ ] Keyboard navigation works

### 1.4 Cross-Browser Check

If time permits, verify in:

- [ ] Chrome
- [ ] Firefox
- [ ] Safari
- [ ] Mobile browser (iOS Safari or Chrome Android)

---

## 2. Deployment Procedures

### 2.1 Vercel Deployment

**Automatic Deployment (Recommended):**

1. Push changes to main branch
   ```bash
   git push origin main
   ```

2. Vercel automatically detects changes and deploys

3. Monitor deployment in Vercel dashboard
   - Go to https://vercel.com/dashboard
   - Select your project
   - Watch deployment progress

4. Wait for "Ready" status

**Manual Deployment:**

```bash
# Install Vercel CLI (if not installed)
npm install -g vercel

# Login (if not logged in)
vercel login

# Deploy to preview
vercel

# Deploy to production
vercel --prod
```

### 2.2 Netlify Deployment

**Automatic Deployment:**

1. Push changes to main branch
   ```bash
   git push origin main
   ```

2. Monitor deployment in Netlify dashboard
   - Go to https://app.netlify.com
   - Select your site
   - Watch build progress in "Deploys" tab

3. Wait for "Published" status

**Manual Deployment:**

```bash
# Install Netlify CLI (if not installed)
npm install -g netlify-cli

# Login (if not logged in)
netlify login

# Deploy to preview
netlify deploy

# Deploy to production
netlify deploy --prod
```

### 2.3 GitHub Pages Deployment

**Via GitHub Actions:**

1. Push changes to main branch
   ```bash
   git push origin main
   ```

2. Go to repository on GitHub

3. Navigate to Actions tab

4. Watch workflow progress

5. Verify deployment in Settings > Pages

**Manual Deployment:**

```bash
# Build the site
npm run build

# Deploy to gh-pages branch (requires gh-pages package)
npm install -g gh-pages
gh-pages -d dist
```

---

## 3. Post-Deployment Verification

### 3.1 Immediate Checks

Within 5 minutes of deployment:

1. **Access the site**
   - Open production URL in incognito/private window
   - Verify site loads completely

2. **Quick smoke test**
   - Play one complete game
   - Verify win is detected
   - Click reset and verify board clears

3. **Console check**
   - Open browser DevTools
   - Check Console for errors
   - Check Network for failed requests

### 3.2 Verification Checklist

- [ ] Site loads without errors
- [ ] Title displays correctly
- [ ] Turn indicator shows "X's Turn"
- [ ] Cells are clickable
- [ ] Marks appear with animation
- [ ] Game can be won
- [ ] "Play Again" button works
- [ ] No console errors

### 3.3 Performance Check

After deployment, run quick performance check:

1. Open https://pagespeed.web.dev
2. Enter production URL
3. Verify performance score is 90+
4. Check for any new recommendations

---

## 4. Rollback Procedures

### 4.1 When to Rollback

Rollback if:
- Site is not loading
- JavaScript errors prevent gameplay
- Severe visual glitches
- Game logic is broken

### 4.2 Vercel Rollback

1. Go to Vercel dashboard
2. Select your project
3. Go to "Deployments" tab
4. Find the last working deployment
5. Click the three dots menu
6. Select "Promote to Production"
7. Confirm the promotion

### 4.3 Netlify Rollback

1. Go to Netlify dashboard
2. Select your site
3. Go to "Deploys" tab
4. Find the last working deploy
5. Click on the deploy
6. Click "Publish deploy"
7. Confirm the publish

### 4.4 GitHub Pages Rollback

**Option 1: Revert commit**
```bash
# Find the commit to revert to
git log --oneline

# Revert to previous commit
git revert HEAD
git push origin main
```

**Option 2: Force push to previous state**
```bash
# Find the last good commit
git log --oneline

# Reset to that commit (CAUTION: destructive)
git reset --hard <commit-hash>
git push --force origin main
```

### 4.5 Post-Rollback

After rolling back:

1. Verify site is working
2. Notify team of rollback
3. Create issue to track the problem
4. Investigate root cause before re-deploying

---

## 5. Emergency Procedures

### 5.1 Site Completely Down

**Symptoms:**
- 404 or 500 errors
- DNS resolution failure
- CDN errors

**Actions:**
1. Check hosting provider status page
   - Vercel: https://www.vercel-status.com
   - Netlify: https://www.netlifystatus.com

2. If provider is up, check deployment status

3. Try rollback to previous deployment

4. If rollback fails, contact provider support

### 5.2 JavaScript Errors Blocking Usage

**Symptoms:**
- White screen
- Console full of errors
- Game not responding

**Actions:**
1. Immediately rollback to previous version
2. Pull the broken changes locally
3. Debug in development environment
4. Fix and redeploy when ready

### 5.3 Performance Degradation

**Symptoms:**
- Slow loading
- Choppy animations
- Unresponsive UI

**Actions:**
1. Check if recent deployment caused issue
2. Run Lighthouse to identify problems
3. Check CDN/hosting provider status
4. Consider rollback if severe

### 5.4 Contact Information

| Role | Contact |
|------|---------|
| Vercel Support | support@vercel.com |
| Netlify Support | support@netlify.com |
| GitHub Support | https://support.github.com |

---

## 6. Deployment Log Template

Use this template to log deployments:

```
## Deployment Record

Date: YYYY-MM-DD
Time: HH:MM (timezone)
Deployer: [Name]
Environment: Production

### Changes Deployed
- [List of changes]

### Pre-Deployment Checks
- [ ] Build successful
- [ ] Linter passed
- [ ] Local testing complete

### Deployment
- Method: [Automatic/Manual]
- Platform: [Vercel/Netlify/GitHub Pages]
- Duration: [X minutes]

### Post-Deployment Verification
- [ ] Site accessible
- [ ] Smoke test passed
- [ ] No console errors

### Issues Encountered
- [None / Description of issues]

### Rollback Required?
- [No / Yes - reason and actions taken]
```

---

## 7. Quick Reference

### Deployment Commands

```bash
# Vercel
vercel --prod

# Netlify
netlify deploy --prod

# Local build and preview
npm run build && npm run preview
```

### Key URLs

| Environment | URL |
|-------------|-----|
| Production | [Your production URL] |
| Preview | [Vercel/Netlify preview URL] |
| Local Dev | http://localhost:5173 |
| Local Preview | http://localhost:4173 |

### Emergency Contacts

| Situation | Action |
|-----------|--------|
| Site down | Rollback immediately |
| Broken functionality | Rollback and investigate |
| Slow performance | Investigate, rollback if severe |
