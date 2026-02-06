# Firebase Admin SDK Auth Reference

## Initialization

```javascript
const admin = require('firebase-admin');

// Auto-initialize (Cloud Functions, Cloud Run with default SA)
admin.initializeApp();

// With service account key
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

// With application default credentials
admin.initializeApp({
  credential: admin.credential.applicationDefault(),
});
```

## User Management

### Create User

```javascript
const user = await admin.auth().createUser({
  email: 'user@example.com',
  emailVerified: false,
  phoneNumber: '+11234567890',
  password: 'secretPassword',
  displayName: 'John Doe',
  photoURL: 'http://example.com/photo.jpg',
  disabled: false,
});
console.log('Created user:', user.uid);
```

### Get User

```javascript
// By UID
const user = await admin.auth().getUser(uid);

// By email
const user = await admin.auth().getUserByEmail(email);

// By phone
const user = await admin.auth().getUserByPhoneNumber(phone);

// Multiple users
const result = await admin.auth().getUsers([
  { uid: 'uid1' },
  { email: 'user@example.com' },
  { phoneNumber: '+11234567890' },
]);
```

### Update User

```javascript
await admin.auth().updateUser(uid, {
  email: 'new@example.com',
  displayName: 'New Name',
  photoURL: 'http://example.com/new-photo.jpg',
  emailVerified: true,
  disabled: false,
  password: 'newPassword',
});
```

### Delete User

```javascript
// Single user
await admin.auth().deleteUser(uid);

// Multiple users (batch)
const result = await admin.auth().deleteUsers([uid1, uid2, uid3]);
console.log(`Deleted ${result.successCount} users`);
console.log(`Failed to delete ${result.failureCount} users`);
```

### List Users

```javascript
// List first 1000 users
const listResult = await admin.auth().listUsers(1000);
listResult.users.forEach(user => {
  console.log(user.uid, user.email);
});

// Paginate
let nextPageToken;
do {
  const result = await admin.auth().listUsers(1000, nextPageToken);
  result.users.forEach(user => console.log(user.uid));
  nextPageToken = result.pageToken;
} while (nextPageToken);
```

## Token Operations

### Verify ID Token

```javascript
try {
  const decodedToken = await admin.auth().verifyIdToken(idToken);
  const uid = decodedToken.uid;
} catch (error) {
  console.error('Invalid token:', error);
}

// Check if token was revoked
const decodedToken = await admin.auth().verifyIdToken(idToken, true);
```

### Create Custom Token

```javascript
// For custom auth integration
const customToken = await admin.auth().createCustomToken(uid);

// With additional claims
const customToken = await admin.auth().createCustomToken(uid, {
  premiumAccount: true,
});
```

### Revoke Refresh Tokens

```javascript
await admin.auth().revokeRefreshTokens(uid);
```

## Session Management

```javascript
// Create session cookie
const expiresIn = 60 * 60 * 24 * 5 * 1000; // 5 days
const sessionCookie = await admin.auth().createSessionCookie(idToken, { expiresIn });

// Verify session cookie
const decodedClaims = await admin.auth().verifySessionCookie(sessionCookie, true);
```

## Import Users

```javascript
const users = [
  {
    uid: 'existing-uid',
    email: 'user@example.com',
    passwordHash: Buffer.from('password-hash'),
    passwordSalt: Buffer.from('salt'),
  },
];

const result = await admin.auth().importUsers(users, {
  hash: {
    algorithm: 'BCRYPT',
  },
});

console.log(`Imported ${result.successCount} users`);
```

## Error Handling

```javascript
try {
  await admin.auth().getUser(uid);
} catch (error) {
  if (error.code === 'auth/user-not-found') {
    console.log('User not found');
  } else if (error.code === 'auth/invalid-uid') {
    console.log('Invalid UID');
  }
}
```

Common error codes:
- `auth/user-not-found`
- `auth/email-already-exists`
- `auth/invalid-email`
- `auth/invalid-uid`
- `auth/phone-number-already-exists`
