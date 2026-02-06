---
name: firebase-emulators
description: This skill should be used when the user asks about "Firebase Emulator Suite", "local development with Firebase", "firebase emulators", "testing without deploying", "emulator data import export", or running Firebase services locally for development and testing.
version: 0.1.0
---

# Firebase Emulator Suite

## Overview

The Emulator Suite provides local versions of Firebase services for development and testing without touching production data.

## Available Emulators

| Emulator | Default Port | Description |
|----------|-------------|-------------|
| Auth | 9099 | User authentication |
| Firestore | 8080 | Document database |
| Realtime Database | 9000 | JSON database |
| Cloud Functions | 5001 | Serverless functions |
| Hosting | 5000 | Static hosting |
| Cloud Storage | 9199 | File storage |
| Pub/Sub | 8085 | Message queue |
| Emulator Hub | 4400 | Management UI |
| Emulator UI | 4000 | Web interface |

## Setup

```bash
# Initialize emulators
firebase init emulators

# Select which emulators to install
# Configures ports in firebase.json
```

### firebase.json Emulator Config

```json
{
  "emulators": {
    "auth": {"port": 9099},
    "firestore": {"port": 8080},
    "functions": {"port": 5001},
    "hosting": {"port": 5000},
    "storage": {"port": 9199},
    "pubsub": {"port": 8085},
    "ui": {"enabled": true, "port": 4000}
  }
}
```

## Running

```bash
# Start all configured emulators
firebase emulators:start

# Start specific emulators
firebase emulators:start --only firestore,auth,functions

# Start with data import
firebase emulators:start --import=./emulator-data

# Start and export data on shutdown
firebase emulators:start --import=./emulator-data --export-on-exit=./emulator-data

# Start for CI (no UI)
firebase emulators:exec "npm test"
```

## Connecting Client SDKs

### JavaScript (Web)

```javascript
import { initializeApp } from 'firebase/app';
import { getAuth, connectAuthEmulator } from 'firebase/auth';
import { getFirestore, connectFirestoreEmulator } from 'firebase/firestore';
import { getStorage, connectStorageEmulator } from 'firebase/storage';
import { getFunctions, connectFunctionsEmulator } from 'firebase/functions';

const app = initializeApp(firebaseConfig);

// Connect to emulators (only in development)
if (location.hostname === 'localhost') {
  connectAuthEmulator(getAuth(app), 'http://localhost:9099');
  connectFirestoreEmulator(getFirestore(app), 'localhost', 8080);
  connectStorageEmulator(getStorage(app), 'localhost', 9199);
  connectFunctionsEmulator(getFunctions(app), 'localhost', 5001);
}
```

### Admin SDK

```javascript
// Admin SDK auto-connects when FIRESTORE_EMULATOR_HOST is set
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';
process.env.FIREBASE_STORAGE_EMULATOR_HOST = 'localhost:9199';
```

## Data Import/Export

```bash
# Export current emulator data
firebase emulators:export ./emulator-data

# Import on start
firebase emulators:start --import=./emulator-data

# Auto-export on shutdown
firebase emulators:start --export-on-exit=./emulator-data
```

## Testing Workflow

1. Start emulators: `firebase emulators:start`
2. Run tests against emulators
3. Tests clear data between runs
4. No production data affected

```bash
# Run tests with emulators
firebase emulators:exec "npm test"

# This starts emulators, runs the command, then shuts down
```

## Emulator UI

Access at `http://localhost:4000` when enabled. Provides:
- Firestore data browser
- Auth user management
- Functions logs
- Storage file browser

For emulator suite details, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/emulators/references/emulator-suite.md`.
For testing patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/emulators/references/emulator-testing.md`.
