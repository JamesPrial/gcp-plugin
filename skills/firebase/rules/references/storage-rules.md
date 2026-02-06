# Cloud Storage Security Rules Reference

## Rule Structure

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /PATH/{file} {
      allow read: if CONDITION;
      allow write: if CONDITION;
    }
  }
}
```

## Operations

| Operation | Description |
|-----------|-------------|
| `read` | `get` + `list` |
| `write` | `create` + `update` + `delete` |
| `get` | Download file |
| `list` | List files |
| `create` | Upload new file |
| `update` | Overwrite existing file |
| `delete` | Delete file |

## Request Properties

| Property | Description |
|----------|-------------|
| `request.auth` | Auth context |
| `request.resource.size` | Upload file size (bytes) |
| `request.resource.contentType` | Upload MIME type |
| `request.resource.name` | File path |
| `request.resource.metadata` | Custom metadata |
| `request.time` | Current timestamp |

## Resource Properties

| Property | Description |
|----------|-------------|
| `resource.name` | Existing file path |
| `resource.size` | Existing file size |
| `resource.contentType` | Existing MIME type |
| `resource.metadata` | Existing custom metadata |
| `resource.generation` | File generation number |
| `resource.metageneration` | Metadata generation |

## Common Patterns

### User-Specific Storage

```
match /users/{userId}/{allPaths=**} {
  allow read: if request.auth != null;
  allow write: if request.auth != null && request.auth.uid == userId;
}
```

### Image Upload with Validation

```
match /images/{imageId} {
  allow read: if true;
  allow write: if request.auth != null
    && request.resource.size < 5 * 1024 * 1024  // 5 MB
    && request.resource.contentType.matches('image/.*');
}
```

### Profile Photos

```
match /profile-photos/{userId} {
  allow read: if true;
  allow write: if request.auth != null
    && request.auth.uid == userId
    && request.resource.size < 2 * 1024 * 1024
    && request.resource.contentType.matches('image/(jpeg|png|webp)');
}
```

### Public Read, Authenticated Write

```
match /public/{allPaths=**} {
  allow read: if true;
  allow write: if request.auth != null;
}
```

### Admin-Only Upload

```
match /admin/{allPaths=**} {
  allow read: if request.auth != null;
  allow write: if request.auth.token.admin == true;
}
```

## Complete Example

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {

    // Public assets (read-only)
    match /public/{allPaths=**} {
      allow read: if true;
      allow write: if false;
    }

    // User uploads
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid == userId
        && request.resource.size < 10 * 1024 * 1024;
      allow delete: if request.auth.uid == userId;
    }

    // Profile photos
    match /avatars/{userId} {
      allow read: if true;
      allow write: if request.auth.uid == userId
        && request.resource.contentType.matches('image/(jpeg|png|webp)')
        && request.resource.size < 2 * 1024 * 1024;
    }
  }
}
```
