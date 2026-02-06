---
name: firebase-functions
description: This skill should be used when the user asks about "Firebase Functions", "Cloud Functions for Firebase", "firebase functions deploy", "function triggers", "callable functions", "scheduled functions", or serverless backend code with Firebase.
version: 0.1.0
---

# Firebase Cloud Functions

## Overview

Cloud Functions for Firebase are serverless functions that run in response to events. V2 functions (built on Cloud Run) are recommended.

## Setup

```bash
# Initialize functions
firebase init functions

# Choose: JavaScript or TypeScript
# Creates: functions/ directory with index.js/ts and package.json
```

## V2 Functions (Recommended)

### HTTP Function

```javascript
const { onRequest } = require("firebase-functions/v2/https");

exports.api = onRequest((req, res) => {
  res.json({ message: "Hello from Firebase!" });
});
```

### Callable Function

```javascript
const { onCall, HttpsError } = require("firebase-functions/v2/https");

exports.addMessage = onCall((request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in");
  }
  const text = request.data.text;
  return { result: `Message: ${text}` };
});
```

### Firestore Trigger

```javascript
const { onDocumentCreated, onDocumentUpdated, onDocumentDeleted } = require("firebase-functions/v2/firestore");

exports.onUserCreated = onDocumentCreated("users/{userId}", (event) => {
  const userData = event.data.data();
  console.log("New user:", userData.name);
});

exports.onPostUpdated = onDocumentUpdated("posts/{postId}", (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  console.log("Title changed from", before.title, "to", after.title);
});
```

### Auth Trigger

```javascript
const { beforeUserCreated, beforeUserSignedIn } = require("firebase-functions/v2/identity");

exports.beforeCreate = beforeUserCreated((event) => {
  if (!event.data.email?.endsWith("@company.com")) {
    throw new HttpsError("permission-denied", "Unauthorized email domain");
  }
});
```

### Storage Trigger

```javascript
const { onObjectFinalized } = require("firebase-functions/v2/storage");

exports.onFileUploaded = onObjectFinalized((event) => {
  const filePath = event.data.name;
  const contentType = event.data.contentType;
  console.log(`File uploaded: ${filePath} (${contentType})`);
});
```

### Scheduled Function

```javascript
const { onSchedule } = require("firebase-functions/v2/scheduler");

exports.dailyCleanup = onSchedule("every day 02:00", async (event) => {
  // Run daily at 2 AM
  await cleanupOldData();
});
```

### Pub/Sub Trigger

```javascript
const { onMessagePublished } = require("firebase-functions/v2/pubsub");

exports.onMessage = onMessagePublished("my-topic", (event) => {
  const message = event.data.message;
  console.log("Message:", message.json);
});
```

## Configuration

### Function Options

```javascript
exports.api = onRequest({
  region: "us-central1",
  memory: "256MiB",
  timeoutSeconds: 60,
  minInstances: 0,
  maxInstances: 10,
  concurrency: 80,
  cors: true,
}, handler);
```

### Environment Variables

```javascript
// Define in firebase.json or via CLI
const { defineString, defineInt } = require("firebase-functions/params");

const apiKey = defineString("API_KEY");
const maxItems = defineInt("MAX_ITEMS", { default: 100 });
```

### Secrets

```javascript
const { defineSecret } = require("firebase-functions/params");
const dbPassword = defineSecret("DB_PASSWORD");

exports.api = onRequest({ secrets: [dbPassword] }, (req, res) => {
  const password = dbPassword.value();
});
```

## Deployment

```bash
# Deploy all functions
firebase deploy --only functions

# Deploy specific function
firebase deploy --only functions:functionName

# Deploy with environment
firebase deploy --only functions --set-env "API_KEY=value"
```

## Local Development

```bash
# Run functions locally
firebase emulators:start --only functions

# Functions shell (interactive testing)
firebase functions:shell
```

For trigger reference, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/functions/references/triggers.md`.
For configuration details, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/functions/references/configuration.md`.
For testing patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/functions/references/testing.md`.
