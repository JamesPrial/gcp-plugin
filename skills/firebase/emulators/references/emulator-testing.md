# Firebase Emulator Testing Patterns Reference

## CI/CD Integration

### GitHub Actions

```yaml
name: Test
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: npm

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 11

      - run: npm ci

      - run: npm ci
        working-directory: functions

      - name: Install Firebase CLI
        run: npm install -g firebase-tools

      - name: Run tests with emulators
        run: firebase emulators:exec "npm test" --project test-project
```

### Docker-Based Testing

```dockerfile
FROM node:20

RUN npm install -g firebase-tools
RUN apt-get update && apt-get install -y default-jre

WORKDIR /app
COPY . .
RUN npm ci
RUN cd functions && npm ci

CMD ["firebase", "emulators:exec", "npm test", "--project", "test-project"]
```

## Test Patterns

### Seed Data Before Tests

```javascript
async function seedTestData(db) {
  const batch = db.batch();

  batch.set(db.doc("users/user1"), {
    name: "Alice",
    email: "alice@test.com",
    role: "admin",
  });

  batch.set(db.doc("users/user2"), {
    name: "Bob",
    email: "bob@test.com",
    role: "member",
  });

  batch.set(db.doc("posts/post1"), {
    title: "Test Post",
    authorId: "user1",
    createdAt: new Date(),
  });

  await batch.commit();
}

beforeEach(async () => {
  await seedTestData(db);
});
```

### Test Helper Functions

```javascript
// Create authenticated client for testing
function getAuthenticatedClient(uid, claims = {}) {
  return testEnv.authenticatedContext(uid, claims);
}

// Assert document exists with expected data
async function assertDocumentData(path, expectedData) {
  const doc = await adminDb.doc(path).get();
  expect(doc.exists).toBe(true);
  expect(doc.data()).toMatchObject(expectedData);
}

// Wait for Cloud Function trigger
async function waitForFunction(ms = 2000) {
  return new Promise(resolve => setTimeout(resolve, ms));
}
```

### Test Cloud Function Side Effects

```javascript
test("onUserCreated creates profile", async () => {
  // Write to trigger the function
  await adminDb.doc("users/new-user").set({
    name: "New User",
    email: "new@test.com",
  });

  // Wait for function to execute
  await waitForFunction(3000);

  // Verify the function's side effect
  const profile = await adminDb.doc("profiles/new-user").get();
  expect(profile.exists).toBe(true);
  expect(profile.data().name).toBe("New User");
});
```

### Test Transactions

```javascript
test("transfer maintains total balance", async () => {
  // Setup accounts
  await adminDb.doc("accounts/a").set({ balance: 100 });
  await adminDb.doc("accounts/b").set({ balance: 50 });

  // Run transfer function
  const transfer = httpsCallable(functions, "transfer");
  await transfer({ from: "a", to: "b", amount: 30 });

  // Verify balances
  const a = await adminDb.doc("accounts/a").get();
  const b = await adminDb.doc("accounts/b").get();
  expect(a.data().balance).toBe(70);
  expect(b.data().balance).toBe(80);
});
```

## Clean-Up Strategies

### Per-Test Cleanup (Recommended)

```javascript
afterEach(async () => {
  // Clear all Firestore data
  await fetch(
    `http://localhost:8080/emulator/v1/projects/test-project/databases/(default)/documents`,
    { method: "DELETE" }
  );
});
```

### Namespace Isolation

Use unique document paths per test:

```javascript
function testCollection(name) {
  return `test-${Date.now()}-${name}`;
}

test("my test", async () => {
  const col = testCollection("users");
  await db.collection(col).doc("user1").set({ name: "Test" });
  // Test logic...
});
```

## Performance Tips

1. **Start emulators once** - Use `firebase emulators:exec` to start/stop around all tests
2. **Minimize seed data** - Only create what each test needs
3. **Use batch writes** - Faster than individual writes for setup
4. **Clear data efficiently** - Use REST API to clear all data between tests
5. **Parallelize carefully** - Tests sharing emulators need data isolation
