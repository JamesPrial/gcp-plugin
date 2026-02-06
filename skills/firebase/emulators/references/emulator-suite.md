# Firebase Emulator Suite Reference

## Configuration (firebase.json)

```json
{
  "emulators": {
    "auth": {
      "port": 9099,
      "host": "localhost"
    },
    "firestore": {
      "port": 8080,
      "host": "localhost"
    },
    "database": {
      "port": 9000,
      "host": "localhost"
    },
    "functions": {
      "port": 5001,
      "host": "localhost"
    },
    "hosting": {
      "port": 5000,
      "host": "localhost"
    },
    "storage": {
      "port": 9199,
      "host": "localhost"
    },
    "pubsub": {
      "port": 8085,
      "host": "localhost"
    },
    "eventarc": {
      "port": 9299,
      "host": "localhost"
    },
    "ui": {
      "enabled": true,
      "port": 4000,
      "host": "localhost"
    },
    "hub": {
      "port": 4400,
      "host": "localhost"
    },
    "logging": {
      "port": 4500,
      "host": "localhost"
    },
    "singleProjectMode": true
  }
}
```

## Commands

```bash
# Start all configured emulators
firebase emulators:start

# Start specific emulators
firebase emulators:start --only firestore,auth,functions

# Start with data import
firebase emulators:start --import=./emulator-data

# Auto-export on exit
firebase emulators:start --export-on-exit=./emulator-data

# Start and run a command (CI mode)
firebase emulators:exec "npm test"
firebase emulators:exec --only firestore "npm test"

# Export data from running emulator
firebase emulators:export ./emulator-data
```

## Environment Variables

When emulators are running, these environment variables are set automatically for Cloud Functions:

| Variable | Value |
|----------|-------|
| `FIRESTORE_EMULATOR_HOST` | `localhost:8080` |
| `FIREBASE_AUTH_EMULATOR_HOST` | `localhost:9099` |
| `FIREBASE_STORAGE_EMULATOR_HOST` | `localhost:9199` |
| `FIREBASE_DATABASE_EMULATOR_HOST` | `localhost:9000` |
| `PUBSUB_EMULATOR_HOST` | `localhost:8085` |

For non-function code, set these manually before initializing Firebase SDKs.

## Emulator UI Features

Access at `http://localhost:4000`:

- **Firestore**: Browse/edit documents, run queries, view indexes
- **Auth**: Create/manage test users, view tokens
- **Storage**: Upload/download files, view metadata
- **Functions**: View logs in real-time
- **Requests**: Monitor all emulator requests

## Data Persistence

```bash
# Export current state
firebase emulators:export ./saved-data

# Import on next start
firebase emulators:start --import=./saved-data

# Combine for seamless dev experience
firebase emulators:start --import=./saved-data --export-on-exit=./saved-data
```

### Export Format

The export creates a directory with:
```
saved-data/
├── auth_export/
│   ├── accounts.json
│   └── config.json
├── firestore_export/
│   ├── all_namespaces/
│   └── firestore_export_metadata
└── storage_export/
    ├── blobs/
    └── metadata/
```

## Emulator REST API

### Clear Firestore Data

```bash
curl -v -X DELETE "http://localhost:8080/emulator/v1/projects/PROJECT/databases/(default)/documents"
```

### Clear Auth Users

```bash
curl -v -X DELETE "http://localhost:9099/emulator/v1/projects/PROJECT/accounts"
```

### Create Auth User via REST

```bash
curl -X POST "http://localhost:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

## Troubleshooting

### Port Conflicts

```bash
# Check what's using a port
lsof -i :8080

# Use custom ports in firebase.json
```

### Java Requirement

Firestore and Database emulators require Java 11+:
```bash
java -version

# Install via brew (macOS)
brew install openjdk@11
```

### Functions Not Triggering

- Verify functions are deployed to the emulator (check terminal output)
- Check that the correct emulator ports are configured
- Ensure `firebase.json` has the correct functions source directory
