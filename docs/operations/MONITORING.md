# Monitoring Guide

## Project: Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Overview](#1-overview)
2. [Monitoring Scope](#2-monitoring-scope)
3. [Hosting Platform Monitoring](#3-hosting-platform-monitoring)
4. [Client-Side Monitoring](#4-client-side-monitoring)
5. [Performance Monitoring](#5-performance-monitoring)
6. [Error Tracking](#6-error-tracking)
7. [Analytics](#7-analytics)

---

## 1. Overview

Tic-Tac-Toe is a static single-page application with no backend infrastructure. Monitoring focuses on:

- **Availability:** Is the site accessible?
- **Performance:** Is the site fast?
- **Errors:** Are there client-side JavaScript errors?
- **Usage:** How many people are playing?

### Monitoring Profile

| Aspect | Complexity | Approach |
|--------|------------|----------|
| Infrastructure | Low | Hosting platform handles |
| Backend | N/A | No backend |
| Frontend | Medium | Browser-based tools |
| Database | N/A | No database |

---

## 2. Monitoring Scope

### What to Monitor

| Metric | Priority | Method |
|--------|----------|--------|
| Site availability | High | Uptime monitoring |
| Page load time | High | Core Web Vitals |
| JavaScript errors | Medium | Error tracking service |
| User count | Low | Analytics |

### What NOT to Monitor

This application does not require monitoring of:
- Server resources (CPU, memory, disk)
- Database performance
- API response times
- Authentication/authorization
- Background jobs

---

## 3. Hosting Platform Monitoring

### 3.1 Vercel (Recommended)

Vercel provides built-in monitoring through the dashboard:

**Available Metrics:**
- Deployment status
- Edge network performance
- Request count
- Bandwidth usage

**Accessing Metrics:**
1. Log in to [vercel.com](https://vercel.com)
2. Select your project
3. Navigate to "Analytics" tab

**Alerts:**
- Deployment failure notifications via email
- Optional Slack/Discord integrations

### 3.2 Netlify

Netlify provides similar monitoring:

**Available Metrics:**
- Build status
- Deploy previews
- Bandwidth usage
- Form submissions (not used)

**Accessing Metrics:**
1. Log in to [netlify.com](https://www.netlify.com)
2. Select your site
3. View "Site overview" and "Analytics"

### 3.3 GitHub Pages

GitHub Pages has limited built-in monitoring:

**Available:**
- Deployment status in Actions tab
- Basic traffic data via Insights

**Recommended Addition:**
- External uptime monitoring (see section 3.4)

### 3.4 External Uptime Monitoring

For any hosting platform, consider adding external uptime checks:

**Free Options:**
- [UptimeRobot](https://uptimerobot.com) - 50 free monitors
- [Freshping](https://www.freshworks.com/website-monitoring/) - 50 free monitors
- [Better Uptime](https://betteruptime.com) - Generous free tier

**Setup Example (UptimeRobot):**
1. Create free account
2. Add new HTTP(s) monitor
3. Set URL to your site
4. Set check interval (5 minutes recommended)
5. Configure alert contacts (email, Slack, etc.)

---

## 4. Client-Side Monitoring

### 4.1 Browser Developer Tools

For development and debugging:

**Performance Tab:**
- Record page load
- Analyze frame rate during animations
- Identify slow operations

**Network Tab:**
- Monitor asset loading
- Check cache effectiveness
- Verify no failed requests

**Console Tab:**
- Check for JavaScript errors
- View warnings

### 4.2 Lighthouse Audits

Run Lighthouse for comprehensive analysis:

```bash
# Via Chrome DevTools
1. Open DevTools (F12)
2. Go to Lighthouse tab
3. Select "Performance" and "Accessibility"
4. Click "Analyze page load"
```

**Target Scores:**
| Category | Target |
|----------|--------|
| Performance | 90+ |
| Accessibility | 100 |
| Best Practices | 100 |
| SEO | 90+ |

---

## 5. Performance Monitoring

### 5.1 Core Web Vitals

Monitor these key metrics:

| Metric | Target | Description |
|--------|--------|-------------|
| LCP (Largest Contentful Paint) | < 2.5s | Time to render main content |
| FID (First Input Delay) | < 100ms | Time to first interaction |
| CLS (Cumulative Layout Shift) | < 0.1 | Visual stability |

### 5.2 Vercel Analytics

If using Vercel, enable Web Analytics:

1. Go to project settings
2. Enable "Web Analytics"
3. View Core Web Vitals in dashboard

### 5.3 PageSpeed Insights

Use Google's free tool:

1. Go to [pagespeed.web.dev](https://pagespeed.web.dev)
2. Enter your site URL
3. Review mobile and desktop scores
4. Address any recommendations

### 5.4 Animation Performance

Ensure animations run at 60fps:

**Testing:**
1. Open Chrome DevTools
2. Go to Performance tab
3. Enable "Screenshots"
4. Record while interacting with game
5. Check for dropped frames (red bars in flame chart)

**Target:** No frame drops during normal interaction

---

## 6. Error Tracking

### 6.1 Basic Approach

For a simple static app, basic error tracking options:

**Option 1: Browser Console Monitoring (Development)**
- Check browser console during testing
- No production tracking

**Option 2: Sentry (Production)**
- Free tier: 5K errors/month
- Automatic error capture
- Stack traces and context

### 6.2 Sentry Setup (Optional)

If error tracking is desired:

```bash
npm install @sentry/react
```

```typescript
// main.tsx
import * as Sentry from '@sentry/react';

Sentry.init({
  dsn: 'YOUR_SENTRY_DSN',
  environment: import.meta.env.MODE,
});
```

### 6.3 Minimal Error Boundary

Simple error handling without external service:

```typescript
// ErrorBoundary.tsx
import { Component, ErrorInfo, ReactNode } from 'react';

interface Props {
  children: ReactNode;
}

interface State {
  hasError: boolean;
}

class ErrorBoundary extends Component<Props, State> {
  state = { hasError: false };

  static getDerivedStateFromError(): State {
    return { hasError: true };
  }

  componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    console.error('Game error:', error, errorInfo);
  }

  render() {
    if (this.state.hasError) {
      return (
        <div>
          <h1>Something went wrong.</h1>
          <button onClick={() => window.location.reload()}>
            Reload Game
          </button>
        </div>
      );
    }

    return this.props.children;
  }
}
```

---

## 7. Analytics

### 7.1 Why Analytics?

For a proof-of-concept, analytics are optional. Consider adding if you want to track:

- Number of visitors
- Geographic distribution
- Device types
- Session duration

### 7.2 Privacy-Friendly Options

**Vercel Analytics:**
- Built into Vercel
- No cookie consent required
- Basic metrics only

**Plausible Analytics:**
- Privacy-focused
- No cookies
- GDPR compliant
- Paid, but affordable

**Fathom Analytics:**
- Privacy-focused
- No cookies
- Paid service

### 7.3 Google Analytics Alternative

If detailed analytics are needed:

1. Create Google Analytics 4 property
2. Add tracking code to `index.html`
3. Ensure privacy policy compliance

**Note:** For a simple proof-of-concept, analytics are likely unnecessary overhead.

---

## 8. Monitoring Checklist

### Initial Setup

- [ ] Deploy to hosting platform
- [ ] Verify site is accessible
- [ ] Run Lighthouse audit
- [ ] Set up uptime monitoring (optional)

### Ongoing

- [ ] Check hosting dashboard weekly
- [ ] Review uptime reports monthly
- [ ] Re-run Lighthouse after changes
- [ ] Address any reported errors

### After Changes

- [ ] Verify deployment succeeded
- [ ] Check site loads correctly
- [ ] Test game functionality
- [ ] Check for console errors

---

## 9. Quick Reference

### Key URLs

| Service | URL |
|---------|-----|
| Vercel Dashboard | https://vercel.com/dashboard |
| Netlify Dashboard | https://app.netlify.com |
| PageSpeed Insights | https://pagespeed.web.dev |
| UptimeRobot | https://uptimerobot.com |

### Target Metrics

| Metric | Target |
|--------|--------|
| Uptime | 99.9% |
| Page Load | < 3s |
| Lighthouse Performance | 90+ |
| Animation FPS | 60fps |

### Alert Thresholds

| Condition | Action |
|-----------|--------|
| Site down > 5 min | Investigate immediately |
| LCP > 4s | Optimize loading |
| JavaScript errors | Debug and fix |
