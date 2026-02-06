# Firestore Data Modeling Reference

## Document Size Limits

- Max document size: 1 MB
- Max document depth: 20 levels of nested maps
- Max subcollection depth: 100 levels
- Field name max: 1,500 bytes

## Common Data Models

### User Profile

```
users/{userId}
  - name: string
  - email: string
  - photoURL: string
  - createdAt: timestamp
  - settings: map
    - theme: string
    - notifications: boolean
    - language: string
```

### Blog with Posts and Comments

```
posts/{postId}
  - title: string
  - content: string
  - authorId: string
  - authorName: string  (denormalized)
  - tags: array<string>
  - createdAt: timestamp
  - commentCount: number  (denormalized counter)

posts/{postId}/comments/{commentId}
  - text: string
  - authorId: string
  - authorName: string
  - createdAt: timestamp
```

### E-Commerce

```
products/{productId}
  - name: string
  - price: number
  - category: string
  - inventory: number

orders/{orderId}
  - userId: string
  - status: string
  - total: number
  - createdAt: timestamp
  - items: array<map>
    - productId: string
    - name: string  (denormalized)
    - price: number  (snapshot at order time)
    - quantity: number

users/{userId}/cart/{productId}
  - quantity: number
  - addedAt: timestamp
```

### Chat Application

```
chatRooms/{roomId}
  - name: string
  - members: array<string>
  - lastMessage: map  (denormalized)
    - text: string
    - senderId: string
    - timestamp: timestamp
  - updatedAt: timestamp

chatRooms/{roomId}/messages/{messageId}
  - text: string
  - senderId: string
  - senderName: string
  - timestamp: timestamp
  - readBy: array<string>
```

## Denormalization Patterns

### Embed vs Reference

**Embed when:**
- Data is always read together
- Embedded data is bounded (not growing indefinitely)
- Data belongs to the parent

**Reference when:**
- Data is shared across documents
- Data changes independently
- List is unbounded

### Keeping Denormalized Data in Sync

Use Cloud Functions to propagate changes:

```javascript
exports.onUserUpdate = onDocumentUpdated("users/{userId}", (event) => {
  const newName = event.data.after.data().name;
  const userId = event.params.userId;

  // Update all posts by this user
  const posts = await db.collection('posts')
    .where('authorId', '==', userId).get();

  const batch = db.batch();
  posts.docs.forEach(doc => {
    batch.update(doc.ref, { authorName: newName });
  });
  return batch.commit();
});
```

## Counter Patterns

### Distributed Counter (High Write Throughput)

```
counters/{counterId}/shards/{shardId}
  - count: number

// Write to random shard
const shardId = Math.floor(Math.random() * NUM_SHARDS);
const shardRef = db.doc(`counters/${counterId}/shards/${shardId}`);
await shardRef.update({ count: FieldValue.increment(1) });

// Read total
const shards = await db.collection(`counters/${counterId}/shards`).get();
const total = shards.docs.reduce((sum, doc) => sum + doc.data().count, 0);
```

### Simple Counter (Low Write Throughput)

```javascript
await db.doc('posts/postId').update({
  commentCount: FieldValue.increment(1)
});
```

## Migration Patterns

### Adding a New Field

```javascript
// Backfill with Cloud Function or script
const batch = db.batch();
const snapshot = await db.collection('users').get();
snapshot.docs.forEach(doc => {
  if (!doc.data().newField) {
    batch.update(doc.ref, { newField: 'defaultValue' });
  }
});
await batch.commit();
```

### Restructuring Data

```javascript
// Copy to new structure
const old = await db.collection('oldCollection').get();
const batch = db.batch();
old.docs.forEach(doc => {
  const newRef = db.collection('newCollection').doc(doc.id);
  batch.set(newRef, transformData(doc.data()));
});
await batch.commit();
```

## Anti-Patterns

1. **Unbounded arrays** - Use subcollections instead
2. **Deeply nested data** - Flatten with references
3. **Hot documents** - Distribute writes across shards
4. **Large documents** - Keep under 100 KB for performance
5. **Missing indexes** - Check Firestore console for index suggestions
6. **No pagination** - Always use `limit()` and cursors
