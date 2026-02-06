---
name: gcp-firestore
description: This skill should be used when the user asks about "Firestore", "Firestore data modeling", "Firestore queries", "Firestore indexes", "document database on GCP", "NoSQL on GCP", "Firestore security rules", or real-time data operations with Firestore.
version: 0.1.0
---

# Firestore

## Overview

Firestore is a serverless, scalable NoSQL document database. Supports real-time listeners, offline sync, and automatic scaling. Two modes: Native mode (document DB) and Datastore mode (key-value).

## Data Modeling

### Document Structure

```
users (collection)
  └── userId (document)
        ├── name: "Alice"
        ├── email: "alice@example.com"
        └── posts (subcollection)
              └── postId (document)
                    ├── title: "Hello"
                    └── content: "World"
```

### Key Principles

1. **Denormalize for read performance** - Duplicate data to avoid joins
2. **Structure for queries** - Model data based on how you query it
3. **Keep documents small** - Max 1 MB per document
4. **Use subcollections for unbounded lists** - Not arrays in documents
5. **Avoid deep nesting** - Max 100 subcollection levels

### Common Patterns

**User profiles with embedded data:**
```json
{
  "name": "Alice",
  "email": "alice@example.com",
  "settings": {
    "theme": "dark",
    "notifications": true
  }
}
```

**Reference pattern (when data is shared):**
```json
{
  "title": "Blog Post",
  "authorRef": "/users/userId",
  "authorName": "Alice"
}
```

## MCP Tools for Firestore

The Firebase MCP server provides Firestore tools. Prefer these for CRUD operations:

- `getDocument` - Read a document by path
- `listDocuments` - List documents in a collection
- `addDocument` - Add with auto-generated ID
- `setDocument` - Create or overwrite at specific path
- `updateDocument` - Update specific fields
- `deleteDocument` - Delete a document
- `queryDocuments` - Query with filters
- `listCollections` - List collections

## CLI Operations

```bash
# Delete a document
firebase firestore:delete users/userId

# Delete a collection
firebase firestore:delete users --recursive

# Export data
gcloud firestore export gs://BUCKET/backup

# Import data
gcloud firestore import gs://BUCKET/backup

# Create composite index
gcloud firestore indexes composite create \
  --collection-group=COLLECTION \
  --field-config=field-path=FIELD1,order=ASCENDING \
  --field-config=field-path=FIELD2,order=DESCENDING
```

## Query Patterns

### Basic Queries (client SDK patterns)

```javascript
// Equality
db.collection('users').where('status', '==', 'active')

// Range
db.collection('events').where('date', '>=', startDate).where('date', '<=', endDate)

// Array contains
db.collection('posts').where('tags', 'array-contains', 'javascript')

// In query
db.collection('users').where('status', 'in', ['active', 'pending'])

// Compound query (needs composite index)
db.collection('posts')
  .where('author', '==', 'userId')
  .orderBy('createdAt', 'desc')
  .limit(10)
```

### Query Limitations

- No OR queries across different fields (use `in` for same field)
- Range filters on only one field
- `!=` and `not-in` have limitations
- Composite indexes required for multi-field queries
- No full-text search (use Algolia or Typesense)

## Indexes

- **Single-field indexes**: Automatic for all fields
- **Composite indexes**: Required for queries on multiple fields
- Define in `firestore.indexes.json` or create via CLI/console

```json
{
  "indexes": [
    {
      "collectionGroup": "posts",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "author", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    }
  ]
}
```

For data modeling patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/data/firestore/references/data-modeling.md`.
For query and index details, read `${CLAUDE_PLUGIN_ROOT}/skills/data/firestore/references/queries-indexes.md`.
For security rules, read `${CLAUDE_PLUGIN_ROOT}/skills/data/firestore/references/security-rules.md`.
