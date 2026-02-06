# Firestore Queries and Indexes Reference

## Query Operators

| Operator | Description | Example |
|----------|-------------|---------|
| `==` | Equal | `.where('status', '==', 'active')` |
| `!=` | Not equal | `.where('status', '!=', 'deleted')` |
| `<` | Less than | `.where('age', '<', 30)` |
| `<=` | Less or equal | `.where('age', '<=', 30)` |
| `>` | Greater than | `.where('price', '>', 100)` |
| `>=` | Greater or equal | `.where('price', '>=', 100)` |
| `in` | In array | `.where('status', 'in', ['active', 'pending'])` |
| `not-in` | Not in array | `.where('status', 'not-in', ['deleted'])` |
| `array-contains` | Array has value | `.where('tags', 'array-contains', 'js')` |
| `array-contains-any` | Array has any | `.where('tags', 'array-contains-any', ['js', 'py'])` |

## Query Limitations

1. **Range filters on one field only** per query
2. **`in` limited to 30 values**
3. **`not-in` limited to 10 values**
4. **No OR across different fields** (use union of queries client-side)
5. **`!=` excludes documents missing the field**
6. **`array-contains` and `array-contains-any` cannot be combined**
7. **Order must match inequality filter field**

## Compound Queries

```javascript
// Needs composite index: (status ASC, createdAt DESC)
db.collection('posts')
  .where('status', '==', 'published')
  .orderBy('createdAt', 'desc')
  .limit(20)

// Range on one field + equality on another (needs composite index)
db.collection('products')
  .where('category', '==', 'electronics')
  .where('price', '>=', 100)
  .where('price', '<=', 500)
  .orderBy('price')
```

## Pagination

```javascript
// First page
const first = await db.collection('posts')
  .orderBy('createdAt', 'desc')
  .limit(20)
  .get();

// Next page using cursor
const lastDoc = first.docs[first.docs.length - 1];
const next = await db.collection('posts')
  .orderBy('createdAt', 'desc')
  .startAfter(lastDoc)
  .limit(20)
  .get();
```

## Collection Group Queries

Query across all subcollections with the same name:

```javascript
// Query all 'comments' subcollections across all posts
db.collectionGroup('comments')
  .where('authorId', '==', userId)
  .orderBy('createdAt', 'desc')
  .get()
```

Requires a collection group index.

## Indexes

### Single-Field Indexes

Automatically created for every field. Support:
- Equality queries on single field
- Range queries on single field
- `orderBy` on single field

### Composite Indexes

Required for queries that:
- Filter on multiple fields
- Filter and order on different fields
- Use `array-contains` with other filters

### firestore.indexes.json

```json
{
  "indexes": [
    {
      "collectionGroup": "posts",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "status", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "comments",
      "queryScope": "COLLECTION_GROUP",
      "fields": [
        {"fieldPath": "authorId", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    }
  ],
  "fieldOverrides": [
    {
      "collectionGroup": "large_collection",
      "fieldPath": "rarely_queried_field",
      "indexes": []
    }
  ]
}
```

### Managing Indexes

```bash
# Deploy indexes
firebase deploy --only firestore:indexes

# Create via CLI
gcloud firestore indexes composite create \
  --collection-group=posts \
  --field-config=field-path=status,order=ASCENDING \
  --field-config=field-path=createdAt,order=DESCENDING

# List indexes
gcloud firestore indexes composite list

# Delete index
gcloud firestore indexes composite delete INDEX_ID
```

### Index Exemptions

Exclude fields from automatic indexing to reduce storage costs:

```json
{
  "fieldOverrides": [
    {
      "collectionGroup": "logs",
      "fieldPath": "payload",
      "indexes": []
    }
  ]
}
```

## Real-Time Listeners

```javascript
// Listen to document changes
const unsubscribe = db.doc('users/userId').onSnapshot(doc => {
  console.log('Current data:', doc.data());
});

// Listen to query results
const unsubscribe = db.collection('posts')
  .where('status', '==', 'published')
  .onSnapshot(snapshot => {
    snapshot.docChanges().forEach(change => {
      if (change.type === 'added') { /* new doc */ }
      if (change.type === 'modified') { /* updated doc */ }
      if (change.type === 'removed') { /* deleted doc */ }
    });
  });
```

## Aggregation Queries

```javascript
// Count
const snapshot = await db.collection('posts')
  .where('status', '==', 'published')
  .count()
  .get();
console.log(snapshot.data().count);

// Sum
const snapshot = await db.collection('orders')
  .where('userId', '==', uid)
  .aggregate({ totalAmount: AggregateField.sum('amount') })
  .get();

// Average
const snapshot = await db.collection('reviews')
  .aggregate({ avgRating: AggregateField.average('rating') })
  .get();
```
