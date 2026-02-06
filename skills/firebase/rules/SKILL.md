---
name: firebase-rules
description: This skill should be used when the user asks about "security rules", "Firestore rules", "Storage rules", "Firebase security", "access control in Firebase", "rules testing", or writing, testing, or deploying Firebase Security Rules.
version: 0.1.0
---

# Firebase Security Rules

## Overview

Security Rules control access to Firestore, Cloud Storage, and Realtime Database. Rules are evaluated server-side and cannot be bypassed by clients.

## Firestore Rules

### Basic Structure

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Rules go here
    match /COLLECTION/{documentId} {
      allow read: if CONDITION;
      allow write: if CONDITION;
    }
  }
}
```

### Operations

| Operation | Covers |
|-----------|--------|
| `read` | `get`, `list` |
| `write` | `create`, `update`, `delete` |
| `get` | Single document read |
| `list` | Query/collection read |
| `create` | New document write |
| `update` | Existing document write |
| `delete` | Document deletion |

### Common Patterns

**Public read, authenticated write:**
```
match /posts/{postId} {
  allow read: if true;
  allow write: if request.auth != null;
}
```

**Owner-only access:**
```
match /users/{userId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

**Role-based access (via custom claims):**
```
match /admin/{document} {
  allow read, write: if request.auth.token.role == 'admin';
}
```

**Field-level validation:**
```
match /posts/{postId} {
  allow create: if request.auth != null
    && request.resource.data.title is string
    && request.resource.data.title.size() > 0
    && request.resource.data.title.size() <= 200
    && request.resource.data.authorId == request.auth.uid
    && request.resource.data.createdAt == request.time;

  allow update: if request.auth != null
    && request.auth.uid == resource.data.authorId
    && request.resource.data.authorId == resource.data.authorId
    && request.resource.data.createdAt == resource.data.createdAt;
}
```

**Custom functions:**
```
function isSignedIn() {
  return request.auth != null;
}

function isOwner(userId) {
  return isSignedIn() && request.auth.uid == userId;
}

function hasRole(role) {
  return isSignedIn() && request.auth.token.role == role;
}

match /users/{userId} {
  allow read: if isSignedIn();
  allow write: if isOwner(userId);
}

match /admin/{doc} {
  allow read, write: if hasRole('admin');
}
```

## MCP Tools for Rules

The Firebase MCP server can manage security rules:
- `getFirestoreRules` - Get current rules
- `getStorageRules` - Get storage rules
- `validateRules` - Validate syntax
- `updateFirestoreRules` - Deploy new rules
- `updateStorageRules` - Deploy storage rules

## Cloud Storage Rules

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null
        && request.auth.uid == userId
        && request.resource.size < 5 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
  }
}
```

## Deployment

```bash
# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Storage rules
firebase deploy --only storage

# Deploy all rules
firebase deploy --only firestore:rules,storage
```

## Testing Rules

```bash
# Use emulator for testing
firebase emulators:start --only firestore

# Run rules unit tests
npm test
```

For Firestore rules reference, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/rules/references/firestore-rules.md`.
For Storage rules reference, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/rules/references/storage-rules.md`.
For testing patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/rules/references/testing-rules.md`.
