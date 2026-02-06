---
description: Initialize Firebase in the current project with guided setup for selected features
argument-hint: "[features: hosting,functions,firestore,emulators]"
allowed-tools: ["Bash(firebase:*)", "Bash(gcloud:*)", "Read", "Write"]
---

Guide the user through Firebase initialization for the current project.

## 1. Check Prerequisites

- Verify `firebase` CLI is installed: `which firebase`
- Check authentication: `firebase login:list`
- If not authenticated, instruct user to run `firebase login`

## 2. Select Project

- List available projects: `firebase projects:list`
- Ask user to select a project or create a new one
- Set active project: `firebase use PROJECT_ID`

## 3. Select Features

If `$ARGUMENTS` is provided, parse the comma-separated feature list. Otherwise, ask the user which features to enable:

- **Hosting** - Static site or web app hosting
- **Functions** - Cloud Functions for Firebase
- **Firestore** - Firestore database and security rules
- **Storage** - Cloud Storage rules
- **Emulators** - Local development emulator suite
- **Realtime Database** - Legacy realtime database

## 4. Initialize Features

For each selected feature, set up the configuration:

### Hosting
- Ask for the public directory (default: `public` or `dist`)
- Ask if it's a single-page app (add SPA rewrite)
- Create `firebase.json` hosting config

### Functions
- Ask for language: JavaScript or TypeScript
- The `functions/` directory will be created with a starter template
- Install dependencies: `cd functions && npm install`

### Firestore
- Create `firestore.rules` with a starter template
- Create `firestore.indexes.json`
- Add Firestore config to `firebase.json`

### Storage
- Create `storage.rules` with a starter template
- Add Storage config to `firebase.json`

### Emulators
- Ask which emulators to install (Auth, Firestore, Functions, Hosting, Storage)
- Configure ports in `firebase.json`
- Download emulator binaries

## 5. Verify Configuration

- Read and display the generated `firebase.json`
- Read and display `.firebaserc`
- Report what was configured

## 6. Next Steps

Suggest:
- Run `firebase emulators:start` to test locally
- Run `firebase deploy` to deploy
- Edit security rules in `firestore.rules` or `storage.rules`
