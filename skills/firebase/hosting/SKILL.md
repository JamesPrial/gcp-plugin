---
name: firebase-hosting
description: This skill should be used when the user asks about "Firebase Hosting", "deploy a website to Firebase", "static site hosting", "Firebase preview channels", "firebase.json hosting config", "custom domain on Firebase", or deploying web apps with Firebase Hosting.
version: 0.1.0
---

# Firebase Hosting

## Overview

Firebase Hosting provides fast, secure hosting for web apps, static content, and microservices. Serves content over a global CDN with automatic SSL.

## Setup

```bash
# Initialize hosting
firebase init hosting

# This creates:
# - firebase.json (hosting configuration)
# - public/ directory (or your build output directory)
# - .firebaserc (project aliases)
```

## firebase.json Configuration

```json
{
  "hosting": {
    "public": "dist",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      {
        "source": "/api/**",
        "function": "api"
      },
      {
        "source": "**",
        "destination": "/index.html"
      }
    ],
    "redirects": [
      {
        "source": "/old-page",
        "destination": "/new-page",
        "type": 301
      }
    ],
    "headers": [
      {
        "source": "**/*.@(js|css)",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "max-age=31536000"
          }
        ]
      }
    ]
  }
}
```

## Deployment

```bash
# Deploy hosting only
firebase deploy --only hosting

# Deploy to specific site (multi-site projects)
firebase deploy --only hosting:SITE_ID

# Preview before deploying
firebase hosting:channel:deploy preview-name

# Open deployed site
firebase open hosting:site
```

## Preview Channels

Test changes without deploying to production:

```bash
# Create a preview channel
firebase hosting:channel:deploy CHANNEL_NAME

# Create with expiry
firebase hosting:channel:deploy CHANNEL_NAME --expires 7d

# List channels
firebase hosting:channel:list

# Delete channel
firebase hosting:channel:delete CHANNEL_NAME
```

Preview URLs look like: `https://PROJECT--CHANNEL-HASH.web.app`

## Multi-Site Hosting

Host multiple sites from one Firebase project:

```bash
# Add a site
firebase hosting:sites:create SITE_ID

# Target a site
firebase target:apply hosting ALIAS SITE_ID
```

```json
{
  "hosting": [
    {
      "target": "app",
      "public": "app/dist",
      "rewrites": [{"source": "**", "destination": "/index.html"}]
    },
    {
      "target": "admin",
      "public": "admin/dist"
    }
  ]
}
```

## Web Framework Support

Firebase Hosting supports SSR frameworks:

```bash
# Initialize with framework support
firebase init hosting

# Supports: Next.js, Angular, Nuxt, etc.
# Automatically deploys to Cloud Run for SSR
firebase experiments:enable webframeworks
firebase init hosting
```

## SPA Configuration

For single-page apps, rewrite all routes to index.html:

```json
{
  "hosting": {
    "public": "dist",
    "rewrites": [
      {"source": "**", "destination": "/index.html"}
    ]
  }
}
```

## Custom Domains

```bash
# Add custom domain
firebase hosting:sites:update SITE_ID --custom-domain example.com
```

Or configure via Firebase Console > Hosting > Custom Domains.

For hosting configuration details, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/hosting/references/deploy-config.md`.
For custom domain setup, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/hosting/references/custom-domains.md`.
