# Firestore Security Rules Reference

See also the dedicated Firebase Rules skill at `${CLAUDE_PLUGIN_ROOT}/skills/firebase/rules/SKILL.md` for comprehensive rule patterns.

## Quick Reference

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Public read, authenticated write
    match /public/{document} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    // Owner-only access
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Role-based access
    match /admin/{document} {
      allow read, write: if request.auth.token.admin == true;
    }

    // Validated writes
    match /posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null
        && request.resource.data.title is string
        && request.resource.data.title.size() > 0
        && request.resource.data.authorId == request.auth.uid;
    }
  }
}
```

## Key Concepts

- `request.auth` - Authentication context (null if unauthenticated)
- `request.auth.uid` - User's UID
- `request.auth.token` - JWT claims (including custom claims)
- `request.resource.data` - Data being written
- `resource.data` - Existing document data
- `get()` / `exists()` - Read other documents in rules
