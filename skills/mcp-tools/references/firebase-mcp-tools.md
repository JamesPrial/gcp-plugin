# Firebase MCP Server Tools Reference

## Server Details

- **Package**: `firebase-tools` (built-in MCP server)
- **Repository**: [firebase/firebase-tools](https://github.com/firebase/firebase-tools)
- **Tool prefix**: `mcp__firebase__*`
- **Invocation**: `npx firebase-tools@latest experimental:mcp`

## Authentication

Uses the same credentials as the Firebase CLI:
1. User login via `firebase login`
2. Service account via environment variable
3. Application Default Credentials

Priority order:
1. User Token (deprecated)
2. Local Login (`firebase login`)
3. Service Account
4. Application Default Credentials (ADC)

## Tool Categories

### Project Management

| Tool | Description |
|------|-------------|
| `getProjects` | List all Firebase projects accessible to the authenticated user |
| `getProjectDetails` | Get detailed information about a specific Firebase project |
| `createProject` | Create a new Firebase project |
| `addFirebaseToProject` | Enable Firebase on an existing GCP project |
| `getApps` | List apps in a Firebase project |
| `createApp` | Create a new Firebase app (web, iOS, Android) |
| `getAppConfig` | Get SDK configuration for a Firebase app |

### Authentication (Firebase Auth)

| Tool | Description |
|------|-------------|
| `getUsers` | List users with pagination |
| `getUserByEmail` | Look up a user by email address |
| `getUserByUid` | Look up a user by UID |
| `createUser` | Create a new user account |
| `updateUser` | Update user properties (displayName, email, disabled, etc.) |
| `deleteUser` | Delete a user account |
| `setCustomClaims` | Set custom claims on a user (for role-based access) |

### Firestore

| Tool | Description |
|------|-------------|
| `getDocument` | Read a single document by path |
| `listDocuments` | List documents in a collection |
| `addDocument` | Add a new document to a collection (auto-generated ID) |
| `setDocument` | Create or overwrite a document at a specific path |
| `updateDocument` | Update specific fields in a document |
| `deleteDocument` | Delete a document |
| `queryDocuments` | Query documents with filters, ordering, and limits |
| `listCollections` | List top-level collections or subcollections |

### Security Rules

| Tool | Description |
|------|-------------|
| `getFirestoreRules` | Retrieve current Firestore security rules |
| `getStorageRules` | Retrieve current Cloud Storage security rules |
| `getRtdbRules` | Retrieve current Realtime Database security rules |
| `validateRules` | Validate security rules syntax without deploying |
| `updateFirestoreRules` | Deploy new Firestore security rules |
| `updateStorageRules` | Deploy new Cloud Storage security rules |

### Cloud Storage for Firebase

| Tool | Description |
|------|-------------|
| `listBuckets` | List Cloud Storage buckets in the project |
| `listObjects` | List objects in a bucket with optional prefix |
| `getObjectMetadata` | Get metadata for a storage object |
| `deleteObject` | Delete a storage object |

### Cloud Functions for Firebase

| Tool | Description |
|------|-------------|
| `listFunctions` | List deployed Cloud Functions |
| `getFunctionDetails` | Get detailed info about a specific function |
| `getFunctionLogs` | Retrieve logs for a Cloud Function |

### Firebase Hosting

| Tool | Description |
|------|-------------|
| `listSites` | List Hosting sites in the project |
| `getSiteConfig` | Get Hosting configuration for a site |
| `listReleases` | List recent deployments for a site |
| `listChannels` | List preview channels for a site |

### Remote Config

| Tool | Description |
|------|-------------|
| `getRemoteConfig` | Get current Remote Config template |
| `updateRemoteConfig` | Update Remote Config template |

### Cloud Messaging (FCM)

| Tool | Description |
|------|-------------|
| `sendMessage` | Send a push notification message |

### Firebase Data Connect

| Tool | Description |
|------|-------------|
| `getSchema` | Get Data Connect schema |
| `generateSchema` | AI-assisted schema generation |
| `listOperations` | List Data Connect operations |

## Capability Types

The Firebase MCP server provides three types of capabilities:

1. **Tools**: Functions that perform actions (listed above)
2. **Prompts**: Reusable command templates for common workflows
3. **Resources**: Documentation files that provide context to AI models

## Common Usage Patterns

### Managing Users
```
1. Use getUserByEmail to find a user
2. Use updateUser to modify properties
3. Use setCustomClaims for role-based access
```

### Working with Firestore
```
1. Use listCollections to discover structure
2. Use queryDocuments for filtered reads
3. Use addDocument/setDocument for writes
4. Use getFirestoreRules to review access control
```

### Deploying Rules
```
1. Use getFirestoreRules to get current rules
2. Edit rules locally
3. Use validateRules to check syntax
4. Use updateFirestoreRules to deploy
```

## Error Handling

Common errors and solutions:
- **Permission denied**: Check Firebase project access and IAM roles
- **Project not found**: Verify project ID with `firebase projects:list`
- **Not authenticated**: Run `firebase login`
- **API not enabled**: Enable the required Firebase service in the console
