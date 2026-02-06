# Firebase Functions Triggers Reference

## V2 Triggers (Recommended)

### HTTP Triggers

```javascript
const { onRequest } = require("firebase-functions/v2/https");
const { onCall, HttpsError } = require("firebase-functions/v2/https");

// HTTP endpoint
exports.api = onRequest({ cors: true }, (req, res) => { });

// Callable function (client SDK integration)
exports.process = onCall({ maxInstances: 10 }, (request) => {
  const data = request.data;
  const auth = request.auth;
  return { result: "done" };
});
```

### Firestore Triggers

```javascript
const { onDocumentCreated, onDocumentUpdated, onDocumentDeleted, onDocumentWritten } = require("firebase-functions/v2/firestore");

// Document created
exports.onCreate = onDocumentCreated("collection/{docId}", (event) => {
  const data = event.data.data();
  const docId = event.params.docId;
});

// Document updated
exports.onUpdate = onDocumentUpdated("collection/{docId}", (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
});

// Document deleted
exports.onDelete = onDocumentDeleted("collection/{docId}", (event) => {
  const data = event.data.data();
});

// Any write (create, update, delete)
exports.onWrite = onDocumentWritten("collection/{docId}", (event) => {
  const beforeData = event.data.before.exists ? event.data.before.data() : null;
  const afterData = event.data.after.exists ? event.data.after.data() : null;
});

// Nested path
exports.onComment = onDocumentCreated("posts/{postId}/comments/{commentId}", (event) => {
  const postId = event.params.postId;
  const commentId = event.params.commentId;
});
```

### Auth Triggers

```javascript
const { beforeUserCreated, beforeUserSignedIn } = require("firebase-functions/v2/identity");

// Before user creation (blocking)
exports.beforeCreate = beforeUserCreated((event) => {
  const user = event.data;
  // Return modified user or throw to block
  return { displayName: user.email.split('@')[0] };
});

// Before sign-in (blocking)
exports.beforeSignIn = beforeUserSignedIn((event) => {
  if (event.data.disabled) {
    throw new HttpsError("permission-denied", "Account disabled");
  }
});
```

### Storage Triggers

```javascript
const { onObjectFinalized, onObjectDeleted, onObjectArchived, onObjectMetadataUpdated } = require("firebase-functions/v2/storage");

// Object uploaded/overwritten
exports.onUpload = onObjectFinalized({ bucket: "my-bucket" }, (event) => {
  const filePath = event.data.name;
  const contentType = event.data.contentType;
  const size = event.data.size;
});
```

### Pub/Sub Triggers

```javascript
const { onMessagePublished } = require("firebase-functions/v2/pubsub");

exports.onMessage = onMessagePublished("my-topic", (event) => {
  const data = event.data.message.json;
  const attributes = event.data.message.attributes;
});
```

### Scheduled Triggers

```javascript
const { onSchedule } = require("firebase-functions/v2/scheduler");

// Cron expression
exports.daily = onSchedule("0 0 * * *", async (event) => { });

// Every N minutes/hours
exports.hourly = onSchedule("every 1 hours", async (event) => { });

// With timezone
exports.nightly = onSchedule({
  schedule: "0 2 * * *",
  timeZone: "America/New_York",
}, async (event) => { });
```

### Task Queue Triggers

```javascript
const { onTaskDispatched } = require("firebase-functions/v2/tasks");

exports.processTask = onTaskDispatched({
  retryConfig: { maxAttempts: 5, minBackoffSeconds: 30 },
  rateLimits: { maxConcurrentDispatches: 6 },
}, async (req) => {
  const data = req.data;
});
```

### Eventarc Triggers (Custom Events)

```javascript
const { onCustomEventPublished } = require("firebase-functions/v2/eventarc");

exports.onCustomEvent = onCustomEventPublished("my-event-type", (event) => {
  const data = event.data;
});
```

## V1 Triggers (Legacy)

```javascript
const functions = require("firebase-functions");

// HTTP
exports.api = functions.https.onRequest((req, res) => { });

// Firestore
exports.onCreate = functions.firestore.document("col/{id}").onCreate((snap, ctx) => { });

// Auth
exports.onCreateUser = functions.auth.user().onCreate((user) => { });

// Storage
exports.onUpload = functions.storage.object().onFinalize((object) => { });

// Pub/Sub
exports.onMessage = functions.pubsub.topic("topic").onPublish((message) => { });

// Scheduled
exports.daily = functions.pubsub.schedule("every day 00:00").onRun((context) => { });
```
