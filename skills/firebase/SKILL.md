---
name: firebase-core
description: This skill should be used when the user asks about "Firebase", "firebase CLI", "firebase deploy", "Firebase project", "Firebase Hosting", "Firebase Authentication", "Firebase Functions", "Firebase Security Rules", "Firebase Emulators", "Firebase App Check", or any Firebase service. Routes to specific Firebase service skills and provides core firebase CLI patterns.
version: 0.1.0
---

# Firebase

## Service Routing

Route the user's question to the appropriate sub-skill:

- **Hosting / Deploy web app / Static site** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/hosting/SKILL.md`
  - Hosting configuration, deployment, preview channels, custom domains
- **Authentication / Sign-in / User management** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/auth/SKILL.md`
  - Auth providers, custom claims, Admin SDK, multi-factor auth
- **Cloud Functions / Serverless backend** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/functions/SKILL.md`
  - Triggers, v2 functions, deployment, environment variables
- **Security Rules / Access control** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/rules/SKILL.md`
  - Firestore rules, Storage rules, rule testing
- **Emulator Suite / Local development** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/emulators/SKILL.md`
  - Emulator setup, connecting SDKs, data import/export
- **App Check / Abuse protection** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/app-check/SKILL.md`
  - Provider configuration, enforcement, debug tokens
- **Firestore data operations** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/firestore/SKILL.md`
  - Data modeling, queries, indexes (in data skill tree)

## MCP Tools

The bundled Firebase MCP server provides 30+ structured tools as `mcp__firebase__*`. Prefer MCP tools for Firebase operations. They cover project management, auth user operations, Firestore CRUD, security rules, and more.

For MCP tool details, read `${CLAUDE_PLUGIN_ROOT}/skills/mcp-tools/SKILL.md`.

## Firebase CLI Quick Reference

### Authentication

```bash
firebase login                                 # Browser-based login
firebase login:ci                              # CI token-based login
firebase logout                                # Log out
```

### Project Management

```bash
firebase projects:list                         # List all projects
firebase use PROJECT_ID                        # Set active project
firebase use --add                             # Add project alias
firebase init                                  # Initialize Firebase in directory
```

### Deployment

```bash
firebase deploy                                # Deploy all configured services
firebase deploy --only hosting                 # Deploy hosting only
firebase deploy --only functions               # Deploy functions only
firebase deploy --only firestore:rules         # Deploy Firestore rules only
firebase deploy --only storage                 # Deploy Storage rules only
firebase deploy --only functions:functionName  # Deploy specific function
```

### Development

```bash
firebase serve                                 # Start local dev server
firebase emulators:start                       # Start emulator suite
firebase emulators:start --import=./data       # Start with imported data
firebase emulators:export ./data               # Export emulator data
```

### Common Flags

- `-P PROJECT_ID` or `--project PROJECT_ID` - Override active project
- `--json` - Output as JSON
- `--non-interactive` - Disable prompts (for CI/CD)
- `--debug` - Verbose debug output
- `--only SERVICE` - Target specific service

### Configuration Files

- `firebase.json` - Main configuration (hosting, functions, firestore, storage, emulators)
- `.firebaserc` - Project aliases
- `firestore.rules` - Firestore security rules
- `firestore.indexes.json` - Firestore composite index definitions
- `storage.rules` - Cloud Storage security rules
