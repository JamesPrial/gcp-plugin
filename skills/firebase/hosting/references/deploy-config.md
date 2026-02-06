# Firebase Hosting Deploy Configuration Reference

## Full firebase.json Hosting Config

```json
{
  "hosting": {
    "public": "dist",
    "ignore": [
      "firebase.json",
      "**/.*",
      "**/node_modules/**"
    ],
    "rewrites": [],
    "redirects": [],
    "headers": [],
    "cleanUrls": true,
    "trailingSlash": false,
    "i18n": {
      "root": "/intl"
    }
  }
}
```

## Rewrites

### SPA Rewrite

```json
{"source": "**", "destination": "/index.html"}
```

### Cloud Functions Rewrite

```json
{"source": "/api/**", "function": "api"}
```

### Cloud Run Rewrite

```json
{"source": "/api/**", "run": {"serviceId": "my-service", "region": "us-central1"}}
```

### Dynamic Links (Deprecated)

```json
{"source": "/**", "dynamicLinks": true}
```

## Redirects

```json
{
  "redirects": [
    {"source": "/old", "destination": "/new", "type": 301},
    {"source": "/blog/:slug", "destination": "https://blog.example.com/:slug", "type": 302},
    {"source": "/docs/:version/**", "destination": "/docs/latest/**", "type": 301}
  ]
}
```

## Headers

```json
{
  "headers": [
    {
      "source": "**",
      "headers": [
        {"key": "X-Frame-Options", "value": "SAMEORIGIN"},
        {"key": "X-Content-Type-Options", "value": "nosniff"},
        {"key": "X-XSS-Protection", "value": "1; mode=block"}
      ]
    },
    {
      "source": "**/*.@(jpg|jpeg|gif|png|svg|webp)",
      "headers": [
        {"key": "Cache-Control", "value": "max-age=31536000, immutable"}
      ]
    },
    {
      "source": "**/*.@(js|css)",
      "headers": [
        {"key": "Cache-Control", "value": "max-age=31536000, immutable"}
      ]
    },
    {
      "source": "/api/**",
      "headers": [
        {"key": "Cache-Control", "value": "no-store"},
        {"key": "Access-Control-Allow-Origin", "value": "*"}
      ]
    }
  ]
}
```

## Glob Patterns

| Pattern | Matches |
|---------|---------|
| `**` | Any path |
| `*` | Any single segment |
| `**/*.js` | All .js files |
| `/api/**` | Anything under /api/ |
| `/:segment` | Named capture |
| `/:segment/**` | Named capture + wildcard |

## cleanUrls and trailingSlash

```json
{
  "hosting": {
    "cleanUrls": true,
    "trailingSlash": false
  }
}
```

- `cleanUrls: true` - `/about.html` accessible as `/about`
- `trailingSlash: false` - `/about/` redirects to `/about`
- `trailingSlash: true` - `/about` redirects to `/about/`

## Predeploy and Postdeploy Hooks

```json
{
  "hosting": {
    "public": "dist",
    "predeploy": ["npm run build"],
    "postdeploy": "echo 'Deployed!'"
  }
}
```
