# Troubleshooting Guide

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Common Issues](#1-common-issues)
2. [Build Issues](#2-build-issues)
3. [Runtime Issues](#3-runtime-issues)
4. [Performance Issues](#4-performance-issues)
5. [Deployment Issues](#5-deployment-issues)
6. [Browser-Specific Issues](#6-browser-specific-issues)

---

## 1. Common Issues

### Issue: Game Does Not Load

**Symptoms:**
- Blank white page
- Infinite loading spinner
- "JavaScript is required" message

**Diagnosis:**
1. Open browser DevTools (F12)
2. Check Console tab for errors
3. Check Network tab for failed requests

**Solutions:**

| Cause | Solution |
|-------|----------|
| JavaScript disabled | Enable JavaScript in browser settings |
| Failed to load assets | Clear cache and refresh |
| Network error | Check internet connection |
| Build error | Rebuild and redeploy |

---

### Issue: Clicks Not Registering

**Symptoms:**
- Clicking cells does nothing
- Marks do not appear
- Game seems frozen

**Diagnosis:**
1. Check Console for errors
2. Check if game status is 'playing'
3. Inspect cell elements for event listeners

**Solutions:**

| Cause | Solution |
|-------|----------|
| Game is over | Click "Play Again" to reset |
| Cell already occupied | Click an empty cell |
| JavaScript error | Refresh the page |
| Event handler not attached | Check component props |

---

### Issue: Wrong Player Showing

**Symptoms:**
- Turn indicator shows wrong player
- X and O appearing in wrong order

**Diagnosis:**
1. Check if state is updating correctly
2. Verify initial state is correct

**Solutions:**

| Cause | Solution |
|-------|----------|
| State corruption | Refresh the page |
| Logic error | Check useGameLogic hook |

---

### Issue: Win Not Detected

**Symptoms:**
- Three in a row but game continues
- No winner announcement
- Winning cells not highlighted

**Diagnosis:**
1. Verify the winning combination
2. Check checkWinner function
3. Inspect board state in DevTools

**Solutions:**

| Cause | Solution |
|-------|----------|
| Incorrect board state | Debug handleCellClick |
| Missing win combination | Check WIN_COMBINATIONS constant |
| Comparison error | Verify checkWinner logic |

---

### Issue: Animations Not Playing

**Symptoms:**
- Marks appear instantly (no animation)
- Static, choppy interface
- No hover effects

**Diagnosis:**
1. Check if Framer Motion is loaded
2. Verify motion components are used
3. Check for CSS conflicts

**Solutions:**

| Cause | Solution |
|-------|----------|
| Framer Motion not loaded | Check import statements |
| Reduced motion enabled | Check system accessibility settings |
| CSS override | Check for conflicting styles |
| Browser compatibility | Try a different browser |

---

## 2. Build Issues

### Issue: TypeScript Compilation Error

**Symptoms:**
```
error TS2xxx: ...
```

**Diagnosis:**
```bash
# Run TypeScript compiler to see errors
npx tsc --noEmit
```

**Solutions:**

| Error Type | Solution |
|------------|----------|
| Type mismatch | Fix the type annotations |
| Missing import | Add the import statement |
| Unused variable | Remove or use the variable |
| Property does not exist | Check object type definitions |

---

### Issue: Module Not Found

**Symptoms:**
```
Error: Cannot find module 'xxx'
```

**Solutions:**
```bash
# Reinstall dependencies
rm -rf node_modules
npm install

# If a specific package
npm install <package-name>

# If type definitions
npm install @types/<package-name> --save-dev
```

---

### Issue: Build Fails

**Symptoms:**
```
npm run build
# Exits with error
```

**Diagnosis:**
1. Read the error message carefully
2. Check for TypeScript errors
3. Check for ESLint errors

**Solutions:**

| Error | Solution |
|-------|----------|
| TypeScript errors | Fix type errors first |
| ESLint errors | Run `npm run lint` and fix |
| Out of memory | Increase Node.js memory |
| Vite error | Check vite.config.ts |

**Increase Node.js memory:**
```bash
NODE_OPTIONS="--max-old-space-size=4096" npm run build
```

---

### Issue: Lint Errors

**Symptoms:**
```
npm run lint
# Shows warnings or errors
```

**Solutions:**
```bash
# See all errors
npm run lint

# Common fixes:
# - Remove unused imports
# - Add missing types
# - Fix formatting issues
```

---

## 3. Runtime Issues

### Issue: State Not Updating

**Symptoms:**
- UI not reflecting state changes
- Stale data displayed

**Diagnosis:**
1. Add console.log in state update functions
2. Check React DevTools for state values
3. Verify setState is called correctly

**Solutions:**

| Cause | Solution |
|-------|----------|
| Mutating state directly | Always create new objects/arrays |
| Missing dependency | Check useCallback dependencies |
| Async issue | Ensure state updates are in callbacks |

**Correct pattern:**
```typescript
// WRONG - mutating state
prevState.board[index] = 'X';

// CORRECT - create new array
const newBoard = [...prevState.board];
newBoard[index] = 'X';
return { ...prevState, board: newBoard };
```

---

### Issue: Memory Leak Warning

**Symptoms:**
```
Warning: Can't perform a React state update on an unmounted component
```

**Diagnosis:**
- Check for subscriptions or timers
- Verify cleanup in useEffect

**Solutions:**
```typescript
// Add cleanup to useEffect
useEffect(() => {
  const timer = setInterval(...);

  return () => {
    clearInterval(timer); // Cleanup
  };
}, []);
```

---

### Issue: Infinite Re-render

**Symptoms:**
- Browser freezes
- "Maximum update depth exceeded" error

**Diagnosis:**
1. Check useEffect dependencies
2. Look for state updates in render

**Solutions:**

| Cause | Solution |
|-------|----------|
| State update in render | Move to useEffect or handler |
| useEffect missing deps | Add all dependencies |
| Object/array in deps | Use useMemo or primitive values |

---

## 4. Performance Issues

### Issue: Slow Page Load

**Symptoms:**
- Site takes > 3 seconds to load
- Lighthouse performance < 80

**Diagnosis:**
1. Run Lighthouse audit
2. Check Network tab for slow requests
3. Analyze bundle size

**Solutions:**

| Cause | Solution |
|-------|----------|
| Large bundle | Check for unnecessary dependencies |
| Slow CDN | Verify hosting performance |
| No compression | Enable gzip on hosting |
| No caching | Check cache headers |

---

### Issue: Choppy Animations

**Symptoms:**
- Animations stutter
- Frame rate drops below 60fps

**Diagnosis:**
1. Open DevTools Performance tab
2. Record during animation
3. Look for long tasks

**Solutions:**

| Cause | Solution |
|-------|----------|
| Layout thrashing | Batch DOM reads/writes |
| Heavy computation | Move to web worker |
| Too many elements | Reduce component complexity |
| Browser issue | Try different browser |

---

### Issue: High Memory Usage

**Symptoms:**
- Browser becomes slow over time
- Memory keeps increasing

**Diagnosis:**
1. Open DevTools Memory tab
2. Take heap snapshots
3. Compare over time

**Solutions:**

| Cause | Solution |
|-------|----------|
| Event listener leak | Cleanup in useEffect return |
| Closure leak | Check callback references |
| DOM leak | Verify components unmount |

---

## 5. Deployment Issues

### Issue: Deployment Fails

**Symptoms:**
- Build fails on hosting platform
- Deployment stuck

**Diagnosis:**
1. Check build logs on hosting platform
2. Verify build works locally
3. Check Node.js version

**Solutions:**

| Cause | Solution |
|-------|----------|
| Node version mismatch | Set Node version in config |
| Build command wrong | Verify `npm run build` |
| Output directory wrong | Check dist/ is set correctly |
| Dependency issue | Check package-lock.json |

**Set Node version (Vercel):**
```json
// package.json
{
  "engines": {
    "node": "18.x"
  }
}
```

---

### Issue: 404 on Refresh

**Symptoms:**
- Direct URL access returns 404
- Refresh on any page returns 404

**Solutions:**

For SPA, configure routing fallback:

**Vercel** (vercel.json):
```json
{
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ]
}
```

**Netlify** (netlify.toml):
```toml
[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

---

### Issue: Assets Not Loading

**Symptoms:**
- Images/fonts not displaying
- 404 for static files

**Diagnosis:**
1. Check asset paths in built HTML
2. Verify files exist in dist/
3. Check base URL configuration

**Solutions:**

| Cause | Solution |
|-------|----------|
| Wrong base URL | Set `base` in vite.config.ts |
| Missing files | Check build output |
| Case sensitivity | Match file name casing |

---

## 6. Browser-Specific Issues

### Issue: Safari Compatibility

**Symptoms:**
- Works in Chrome but not Safari
- Layout issues in Safari

**Solutions:**

| Issue | Solution |
|-------|----------|
| Flexbox gaps | Use margin instead of gap |
| CSS variables in gradients | Add fallback colors |
| Backdrop filter | Add -webkit- prefix |

---

### Issue: Mobile Touch Issues

**Symptoms:**
- Cells hard to tap
- Double-tap zooms instead of clicking

**Solutions:**
```css
/* Prevent double-tap zoom */
.cell {
  touch-action: manipulation;
}

/* Increase touch target */
.cell {
  min-width: 44px;
  min-height: 44px;
}
```

---

### Issue: Internet Explorer

**Note:** This application does not support Internet Explorer.

Minimum browser requirements:
- Chrome 80+
- Firefox 75+
- Safari 13+
- Edge 80+

---

## 7. Quick Diagnostic Commands

```bash
# Check Node version
node --version

# Check npm version
npm --version

# Verify dependencies
npm ls

# Check for outdated packages
npm outdated

# Security audit
npm audit

# Clean reinstall
rm -rf node_modules package-lock.json
npm install

# Full rebuild
rm -rf dist
npm run build
```

---

## 8. Getting Help

If issues persist:

1. **Search existing issues** in the repository
2. **Check documentation** in /docs folder
3. **Create a new issue** with:
   - Description of the problem
   - Steps to reproduce
   - Expected vs actual behavior
   - Browser and OS information
   - Console error messages
   - Screenshots if applicable
