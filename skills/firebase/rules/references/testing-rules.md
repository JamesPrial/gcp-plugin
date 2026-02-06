# Testing Firebase Security Rules Reference

## Setup

```bash
npm install --save-dev @firebase/rules-unit-testing firebase-admin
```

## Firestore Rules Testing

```javascript
const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const { readFileSync } = require("fs");

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: "test-project",
    firestore: {
      rules: readFileSync("firestore.rules", "utf8"),
      host: "localhost",
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

afterEach(async () => {
  await testEnv.clearFirestore();
});
```

### Test Authenticated Access

```javascript
test("authenticated user can read own profile", async () => {
  // Set up test data
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc("users/user1").set({
      name: "Alice",
      email: "alice@example.com",
    });
  });

  // Test as authenticated user
  const alice = testEnv.authenticatedContext("user1");
  await assertSucceeds(alice.firestore().doc("users/user1").get());
});

test("user cannot read other user profile", async () => {
  const bob = testEnv.authenticatedContext("user2");
  await assertFails(bob.firestore().doc("users/user1").get());
});
```

### Test Unauthenticated Access

```javascript
test("unauthenticated user cannot write", async () => {
  const unauth = testEnv.unauthenticatedContext();
  await assertFails(
    unauth.firestore().doc("posts/post1").set({ title: "Test" })
  );
});
```

### Test Custom Claims

```javascript
test("admin can access admin collection", async () => {
  const admin = testEnv.authenticatedContext("admin-user", {
    admin: true,
    role: "admin",
  });
  await assertSucceeds(admin.firestore().doc("admin/config").get());
});

test("non-admin cannot access admin collection", async () => {
  const user = testEnv.authenticatedContext("regular-user");
  await assertFails(user.firestore().doc("admin/config").get());
});
```

### Test Write Validation

```javascript
test("post must have title", async () => {
  const user = testEnv.authenticatedContext("user1");

  // Missing title - should fail
  await assertFails(
    user.firestore().doc("posts/post1").set({
      content: "No title",
      authorId: "user1",
    })
  );

  // With title - should succeed
  await assertSucceeds(
    user.firestore().doc("posts/post1").set({
      title: "Has Title",
      content: "Content",
      authorId: "user1",
    })
  );
});
```

## Storage Rules Testing

```javascript
const testEnv = await initializeTestEnvironment({
  projectId: "test-project",
  storage: {
    rules: readFileSync("storage.rules", "utf8"),
    host: "localhost",
    port: 9199,
  },
});

test("user can upload to own directory", async () => {
  const user = testEnv.authenticatedContext("user1");
  const storage = user.storage();
  const ref = storage.ref("users/user1/photo.jpg");

  await assertSucceeds(
    ref.put(new Uint8Array([0, 1, 2]), { contentType: "image/jpeg" })
  );
});
```

## Running Tests

```bash
# With emulators already running
npm test

# Start emulators, run tests, shut down
firebase emulators:exec "npm test"

# In CI
firebase emulators:exec --only firestore,auth "npm test" --project test-project
```

## Jest Configuration

```json
{
  "testTimeout": 30000,
  "testEnvironment": "node"
}
```

## Debugging Rules

```bash
# Enable rules debugging in emulator
firebase emulators:start --debug

# Check Firestore emulator logs for rule evaluation details
# Access Emulator UI at http://localhost:4000 for rules playground
```

The Emulator UI includes a Rules Playground where you can test rules interactively without writing code.
