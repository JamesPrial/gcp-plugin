---
name: firebase-auth
description: This skill should be used when the user asks about "Firebase Authentication", "Firebase Auth", "sign-in methods", "user management in Firebase", "custom claims", "Firebase Admin SDK for auth", "multi-factor authentication", or managing user identity with Firebase.
version: 0.1.0
---

# Firebase Authentication

## Overview

Firebase Auth provides backend services, SDKs, and UI libraries for authenticating users. Supports email/password, phone, and federated identity providers (Google, GitHub, Apple, etc.).

## MCP Tools

The Firebase MCP server provides auth tools:
- `getUsers` - List users with pagination
- `getUserByEmail` - Look up by email
- `getUserByUid` - Look up by UID
- `createUser` - Create new user
- `updateUser` - Update user properties
- `deleteUser` - Delete user
- `setCustomClaims` - Set role/permission claims

Prefer MCP tools for user management operations.

## Client SDK Setup

### Web (JavaScript)

```javascript
import { initializeApp } from 'firebase/app';
import { getAuth, signInWithEmailAndPassword, createUserWithEmailAndPassword } from 'firebase/auth';

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);

// Sign up
const userCredential = await createUserWithEmailAndPassword(auth, email, password);

// Sign in
const userCredential = await signInWithEmailAndPassword(auth, email, password);

// Sign out
await auth.signOut();

// Auth state observer
auth.onAuthStateChanged(user => {
  if (user) { /* signed in */ }
  else { /* signed out */ }
});
```

### Google Sign-In

```javascript
import { GoogleAuthProvider, signInWithPopup } from 'firebase/auth';

const provider = new GoogleAuthProvider();
const result = await signInWithPopup(auth, provider);
```

## Admin SDK (Server-Side)

### Node.js

```javascript
const admin = require('firebase-admin');
admin.initializeApp();

// Create user
const user = await admin.auth().createUser({
  email: 'user@example.com',
  password: 'password123',
  displayName: 'User Name',
});

// Get user
const user = await admin.auth().getUserByEmail('user@example.com');

// Update user
await admin.auth().updateUser(uid, { displayName: 'New Name' });

// Delete user
await admin.auth().deleteUser(uid);

// List users
const listResult = await admin.auth().listUsers(1000);
```

### Custom Claims (Role-Based Access)

```javascript
// Set custom claims (server-side)
await admin.auth().setCustomUserClaims(uid, {
  admin: true,
  role: 'editor',
});

// Read claims in client
const idTokenResult = await user.getIdTokenResult();
if (idTokenResult.claims.admin) { /* admin access */ }

// Read claims in security rules
// request.auth.token.admin == true
```

## Verify ID Tokens

```javascript
// Server-side token verification
const decodedToken = await admin.auth().verifyIdToken(idToken);
const uid = decodedToken.uid;
```

## Multi-Factor Authentication

```javascript
import { multiFactor, PhoneAuthProvider, PhoneMultiFactorGenerator } from 'firebase/auth';

// Enroll phone as second factor
const session = await multiFactor(user).getSession();
const phoneOpts = { phoneNumber: '+1234567890', session };
const verificationId = await new PhoneAuthProvider(auth).verifyPhoneNumber(phoneOpts);
// User enters verification code
const cred = PhoneAuthProvider.credential(verificationId, code);
const assertion = PhoneMultiFactorGenerator.assertion(cred);
await multiFactor(user).enroll(assertion, 'Phone');
```

## Common Auth Patterns

1. **Email/Password** - Simplest, good for internal tools
2. **Google/GitHub/Apple** - Social sign-in, good for public apps
3. **Phone Auth** - SMS verification, good for mobile
4. **Anonymous Auth** - Convert visitors later, good for trial experiences
5. **Custom Auth** - Integrate with existing auth systems

For provider configuration, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/auth/references/providers.md`.
For custom claims patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/auth/references/custom-claims.md`.
For Admin SDK reference, read `${CLAUDE_PLUGIN_ROOT}/skills/firebase/auth/references/admin-sdk.md`.
