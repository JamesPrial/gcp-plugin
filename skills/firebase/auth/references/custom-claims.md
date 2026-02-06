# Firebase Auth Custom Claims Reference

## Setting Claims (Server-Side)

```javascript
const admin = require('firebase-admin');

// Set admin claim
await admin.auth().setCustomUserClaims(uid, { admin: true });

// Set role claim
await admin.auth().setCustomUserClaims(uid, { role: 'editor' });

// Set multiple claims
await admin.auth().setCustomUserClaims(uid, {
  admin: true,
  role: 'editor',
  accessLevel: 3,
  organizationId: 'org-123',
});

// Remove all claims
await admin.auth().setCustomUserClaims(uid, null);

// Remove specific claim (preserve others)
const user = await admin.auth().getUser(uid);
const claims = user.customClaims || {};
delete claims.admin;
await admin.auth().setCustomUserClaims(uid, claims);
```

## Reading Claims (Client-Side)

```javascript
// Get ID token result (includes claims)
const idTokenResult = await user.getIdTokenResult();
const claims = idTokenResult.claims;

if (claims.admin) {
  // Show admin UI
}

if (claims.role === 'editor') {
  // Show editor UI
}

// Force refresh after claims change
const idTokenResult = await user.getIdTokenResult(true);
```

## Using Claims in Security Rules

### Firestore Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Admin access
    match /admin/{document} {
      allow read, write: if request.auth.token.admin == true;
    }

    // Role-based access
    match /content/{document} {
      allow read: if true;
      allow write: if request.auth.token.role in ['editor', 'admin'];
    }

    // Organization-scoped access
    match /orgs/{orgId}/{document=**} {
      allow read, write: if request.auth.token.organizationId == orgId;
    }

    // Access level check
    match /premium/{document} {
      allow read: if request.auth.token.accessLevel >= 2;
    }
  }
}
```

### Storage Rules

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /admin/{allPaths=**} {
      allow read, write: if request.auth.token.admin == true;
    }
  }
}
```

## Common Patterns

### Role Hierarchy

```javascript
// Define role hierarchy
const ROLES = {
  viewer: 1,
  editor: 2,
  admin: 3,
  superadmin: 4,
};

// Set role
await admin.auth().setCustomUserClaims(uid, {
  role: 'editor',
  roleLevel: ROLES['editor'],
});
```

In rules:
```
allow write: if request.auth.token.roleLevel >= 2;
```

### Organization Multi-Tenancy

```javascript
// Assign user to organization
await admin.auth().setCustomUserClaims(uid, {
  organizationId: 'org-123',
  orgRole: 'member',
});
```

### Time-Limited Access

```javascript
// Grant temporary access
await admin.auth().setCustomUserClaims(uid, {
  premiumUntil: Date.now() + 30 * 24 * 60 * 60 * 1000, // 30 days
});
```

In rules:
```
allow read: if request.auth.token.premiumUntil > request.time.toMillis();
```

## Limitations

- Claims payload max size: 1000 bytes
- Claims propagate to client on next token refresh (~1 hour)
- Force refresh with `getIdTokenResult(true)` after changes
- Claims are part of the ID token - keep them small
- Do not store user preferences in claims (use Firestore instead)
