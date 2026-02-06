# Firestore Security Rules Reference

## Rule Structure

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /COLLECTION/{documentId} {
      allow OPERATION: if CONDITION;
    }
  }
}
```

## Request Object

| Property | Description |
|----------|-------------|
| `request.auth` | Auth context (null if unauthenticated) |
| `request.auth.uid` | User's UID |
| `request.auth.token.email` | User's email |
| `request.auth.token.email_verified` | Email verified boolean |
| `request.auth.token.phone_number` | Phone number |
| `request.auth.token.name` | Display name |
| `request.auth.token.CLAIM` | Custom claim value |
| `request.resource.data` | Data being written |
| `request.time` | Current server timestamp |
| `request.method` | HTTP method |

## Resource Object

| Property | Description |
|----------|-------------|
| `resource.data` | Existing document data |
| `resource.data.FIELD` | Specific field value |
| `resource.id` | Document ID |
| `resource.__name__` | Full document path |

## Type Checking

```
request.resource.data.name is string
request.resource.data.age is int
request.resource.data.price is float
request.resource.data.active is bool
request.resource.data.tags is list
request.resource.data.address is map
request.resource.data.created is timestamp
```

## String Operations

```
request.resource.data.email.matches('.*@company\\.com')
request.resource.data.name.size() > 0
request.resource.data.name.size() <= 100
request.resource.data.slug.lower() == request.resource.data.slug
```

## List Operations

```
request.resource.data.tags.size() <= 10
'admin' in request.resource.data.roles
request.resource.data.tags.hasAll(['required1', 'required2'])
request.resource.data.tags.hasAny(['option1', 'option2'])
```

## Map Operations

```
request.resource.data.keys().hasAll(['name', 'email'])
request.resource.data.keys().hasOnly(['name', 'email', 'bio'])
request.resource.data.size() <= 10
```

## Cross-Document Rules

```
// Read another document
function getUserRole(userId) {
  return get(/databases/$(database)/documents/users/$(userId)).data.role;
}

// Check if document exists
function isTeamMember(teamId, userId) {
  return exists(/databases/$(database)/documents/teams/$(teamId)/members/$(userId));
}

match /teams/{teamId}/data/{docId} {
  allow read: if isTeamMember(teamId, request.auth.uid);
  allow write: if getUserRole(request.auth.uid) == 'admin';
}
```

**Limits:** Max 10 `get()` and 10 `exists()` calls per request.

## Recursive Wildcards

```
// Match all documents in subcollections
match /users/{userId}/{document=**} {
  allow read: if request.auth.uid == userId;
}
```

## Custom Functions

```
function isSignedIn() {
  return request.auth != null;
}

function isOwner(userId) {
  return isSignedIn() && request.auth.uid == userId;
}

function isAdmin() {
  return isSignedIn() && request.auth.token.admin == true;
}

function hasRole(role) {
  return isSignedIn() && request.auth.token.role == role;
}

function isValidPost() {
  let data = request.resource.data;
  return data.title is string
    && data.title.size() > 0
    && data.title.size() <= 200
    && data.content is string
    && data.authorId == request.auth.uid;
}

function onlyUpdatedFields(fields) {
  return request.resource.data.diff(resource.data).affectedKeys().hasOnly(fields);
}
```

## Complete Example

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() {
      return request.auth != null;
    }

    function isOwner(userId) {
      return isSignedIn() && request.auth.uid == userId;
    }

    // Users
    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isOwner(userId)
        && request.resource.data.keys().hasAll(['name', 'email'])
        && request.resource.data.name is string;
      allow update: if isOwner(userId)
        && request.resource.data.diff(resource.data)
            .affectedKeys().hasOnly(['name', 'bio', 'photoURL']);
      allow delete: if false;
    }

    // Posts
    match /posts/{postId} {
      allow read: if true;
      allow create: if isSignedIn()
        && request.resource.data.authorId == request.auth.uid
        && request.resource.data.title.size() > 0;
      allow update: if isSignedIn()
        && resource.data.authorId == request.auth.uid;
      allow delete: if isSignedIn()
        && resource.data.authorId == request.auth.uid;

      // Comments subcollection
      match /comments/{commentId} {
        allow read: if true;
        allow create: if isSignedIn();
        allow delete: if isSignedIn()
          && resource.data.authorId == request.auth.uid;
      }
    }
  }
}
```
