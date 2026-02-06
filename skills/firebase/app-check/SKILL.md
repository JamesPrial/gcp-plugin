---
name: firebase-app-check
description: This skill should be used when the user asks about "App Check", "Firebase App Check", "protect backend from abuse", "reCAPTCHA Enterprise", "app attestation", "request verification", or protecting Firebase and GCP resources from unauthorized access.
version: 0.1.0
---

# Firebase App Check

## Overview

App Check helps protect backend resources from abuse by ensuring that requests come from genuine apps. Works with Firebase services and custom backends.

## Providers

| Platform | Provider | Description |
|----------|----------|-------------|
| Web | reCAPTCHA Enterprise | Google reCAPTCHA v3 |
| iOS | App Attest | Apple App Attest API |
| iOS | DeviceCheck | Fallback for older iOS |
| Android | Play Integrity | Google Play Integrity API |
| Debug | Debug Provider | For local development |

## Web Setup (reCAPTCHA Enterprise)

### Initialize

```javascript
import { initializeApp } from 'firebase/app';
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from 'firebase/app-check';

const app = initializeApp(firebaseConfig);

const appCheck = initializeAppCheck(app, {
  provider: new ReCaptchaEnterpriseProvider('RECAPTCHA_SITE_KEY'),
  isTokenAutoRefreshEnabled: true,
});
```

### Debug Mode (Development)

```javascript
// Enable debug token in development
if (process.env.NODE_ENV === 'development') {
  self.FIREBASE_APPCHECK_DEBUG_TOKEN = true;
}
```

Register the debug token in Firebase Console > App Check > Apps > Manage debug tokens.

## Server-Side Verification

### Cloud Functions

```javascript
const { onRequest } = require("firebase-functions/v2/https");

exports.api = onRequest({
  enforceAppCheck: true,  // Reject requests without valid App Check token
}, (req, res) => {
  res.json({ data: "Protected data" });
});
```

### Custom Backend

```javascript
const admin = require('firebase-admin');
admin.initializeApp();

async function verifyAppCheckToken(req, res, next) {
  const appCheckToken = req.header('X-Firebase-AppCheck');
  if (!appCheckToken) {
    return res.status(401).json({ error: 'Missing App Check token' });
  }
  try {
    await admin.appCheck().verifyToken(appCheckToken);
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid App Check token' });
  }
}
```

## Enforcement

### Firebase Services

Enable enforcement in Firebase Console for each service:
- Cloud Firestore
- Realtime Database
- Cloud Storage
- Cloud Functions
- Authentication

**Enforcement behavior:** When enforced, requests without valid App Check tokens are rejected.

### Gradual Rollout

1. Enable App Check (monitoring mode) - logs invalid requests
2. Monitor metrics in Firebase Console
3. Enable enforcement after confirming legitimate traffic has tokens

## Protected Services

App Check protects:
- Cloud Firestore
- Realtime Database
- Cloud Storage
- Cloud Functions (callable and HTTP)
- Firebase Authentication (Identity Platform)
- Vertex AI in Firebase

## CLI Commands

```bash
# No specific CLI commands for App Check
# Configuration is done via Firebase Console and client SDK
```

For provider configuration details, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/app-check/references/app-check-config.md`.
