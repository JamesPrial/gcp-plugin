# Firebase Functions Configuration Reference

## Function Options

```javascript
const { onRequest } = require("firebase-functions/v2/https");

exports.api = onRequest({
  // Region
  region: "us-central1",  // or array: ["us-central1", "europe-west1"]

  // Resources
  memory: "256MiB",       // 128MiB, 256MiB, 512MiB, 1GiB, 2GiB, 4GiB, 8GiB, 16GiB, 32GiB
  cpu: 1,                 // 0.083 to 8 (fractional)
  timeoutSeconds: 60,     // Max: 540 (gen1), 3600 (gen2)

  // Scaling
  minInstances: 0,        // Warm instances (avoid cold starts)
  maxInstances: 100,      // Cap scaling
  concurrency: 80,        // Requests per instance (gen2 only)

  // Networking
  cors: true,             // Or specific origins: ["https://example.com"]
  ingressSettings: "ALLOW_ALL",  // ALLOW_ALL, ALLOW_INTERNAL_ONLY, ALLOW_INTERNAL_AND_GCLB
  vpcConnector: "projects/PROJECT/locations/REGION/connectors/CONNECTOR",
  vpcConnectorEgressSettings: "ALL_TRAFFIC",  // ALL_TRAFFIC, PRIVATE_RANGES_ONLY

  // Auth
  invoker: "public",      // "public" or specific service accounts
  serviceAccount: "sa@project.iam.gserviceaccount.com",

  // Secrets
  secrets: [dbPassword],  // defineSecret references
}, handler);
```

## Global Options

Set defaults for all functions:

```javascript
const { setGlobalOptions } = require("firebase-functions/v2");

setGlobalOptions({
  region: "us-central1",
  memory: "256MiB",
  maxInstances: 10,
});
```

## Environment Variables

### Parameterized Configuration (Recommended)

```javascript
const { defineString, defineInt, defineBoolean, defineList } = require("firebase-functions/params");

const apiKey = defineString("API_KEY");
const maxItems = defineInt("MAX_ITEMS", { default: 100 });
const debugMode = defineBoolean("DEBUG", { default: false });
const allowedOrigins = defineList("ALLOWED_ORIGINS");

exports.api = onRequest((req, res) => {
  const key = apiKey.value();
  const max = maxItems.value();
});
```

### .env Files

```
# .env (all environments)
API_URL=https://api.example.com

# .env.local (local emulator only)
API_URL=http://localhost:3000

# .env.PROJECT_ID (project-specific)
API_URL=https://staging-api.example.com
```

## Secrets

```javascript
const { defineSecret } = require("firebase-functions/params");

const dbPassword = defineSecret("DB_PASSWORD");
const apiKey = defineSecret("API_KEY");

// Must declare secrets in function options
exports.api = onRequest({ secrets: [dbPassword, apiKey] }, (req, res) => {
  const pass = dbPassword.value();
  const key = apiKey.value();
});
```

Secrets are stored in Google Secret Manager and mounted at runtime.

```bash
# Set a secret
firebase functions:secrets:set DB_PASSWORD

# List secrets
firebase functions:secrets:get DB_PASSWORD

# Destroy secret
firebase functions:secrets:destroy DB_PASSWORD
```

## Deployment Configuration in firebase.json

```json
{
  "functions": {
    "source": "functions",
    "runtime": "nodejs20",
    "codebase": "default",
    "predeploy": ["npm --prefix \"$RESOURCE_DIR\" run build"],
    "ignore": [
      "node_modules",
      ".git",
      "firebase-debug.log",
      "firebase-debug.*.log",
      "*.local"
    ]
  }
}
```

### Multiple Codebases

```json
{
  "functions": [
    {
      "source": "functions/api",
      "codebase": "api",
      "runtime": "nodejs20"
    },
    {
      "source": "functions/workers",
      "codebase": "workers",
      "runtime": "python312"
    }
  ]
}
```

## Cold Start Optimization

1. **Set `minInstances: 1`** for latency-sensitive functions
2. **Reduce dependencies** - smaller packages = faster startup
3. **Lazy initialization** - initialize heavy clients outside handler
4. **Use gen2** - built on Cloud Run, faster cold starts
5. **Choose appropriate memory** - more memory = more CPU = faster startup

```javascript
// Lazy init pattern
let db;
function getDb() {
  if (!db) {
    const admin = require('firebase-admin');
    db = admin.firestore();
  }
  return db;
}

exports.api = onRequest((req, res) => {
  const firestore = getDb();
});
```
