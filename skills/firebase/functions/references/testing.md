# Firebase Functions Testing Reference

## Emulator Testing

### Start Emulators

```bash
# Start functions emulator (with Firestore for triggers)
firebase emulators:start --only functions,firestore,auth

# Run tests with emulators
firebase emulators:exec "npm test"
```

### Connect to Emulators in Tests

```javascript
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

// Set emulator environment variables
process.env.FIRESTORE_EMULATOR_HOST = "localhost:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099";

const app = initializeApp({ projectId: "test-project" });
const db = getFirestore(app);
const auth = getAuth(app);
```

### Test HTTP Functions

```javascript
const fetch = require("node-fetch");

describe("HTTP functions", () => {
  test("returns 200", async () => {
    const response = await fetch("http://localhost:5001/PROJECT/REGION/api");
    expect(response.status).toBe(200);
    const data = await response.json();
    expect(data.message).toBe("Hello");
  });
});
```

### Test Firestore Triggers

```javascript
describe("Firestore triggers", () => {
  test("creates profile on user creation", async () => {
    // Write to Firestore (triggers the function)
    await db.collection("users").doc("test-user").set({
      name: "Test User",
      email: "test@example.com",
    });

    // Wait for function to execute
    await new Promise(resolve => setTimeout(resolve, 2000));

    // Verify side effect
    const profile = await db.collection("profiles").doc("test-user").get();
    expect(profile.exists).toBe(true);
    expect(profile.data().name).toBe("Test User");
  });

  afterEach(async () => {
    // Clean up test data
    const collections = await db.listCollections();
    for (const col of collections) {
      const docs = await col.listDocuments();
      for (const doc of docs) {
        await doc.delete();
      }
    }
  });
});
```

### Test Callable Functions

```javascript
const { httpsCallable } = require("firebase/functions");
const { initializeApp } = require("firebase/app");
const { getFunctions, connectFunctionsEmulator } = require("firebase/functions");

const app = initializeApp({ projectId: "test-project" });
const functions = getFunctions(app);
connectFunctionsEmulator(functions, "localhost", 5001);

test("callable function", async () => {
  const addMessage = httpsCallable(functions, "addMessage");
  const result = await addMessage({ text: "Hello" });
  expect(result.data.result).toBe("Message: Hello");
});
```

## Unit Testing (Without Emulators)

### firebase-functions-test

```bash
npm install --save-dev firebase-functions-test
```

```javascript
const test = require("firebase-functions-test")();
const myFunctions = require("../index");

describe("Unit tests", () => {
  afterAll(() => test.cleanup());

  test("HTTP function", () => {
    const req = { query: { name: "World" } };
    const res = {
      json: (data) => {
        expect(data.message).toBe("Hello World");
      },
    };
    myFunctions.helloWorld(req, res);
  });

  test("Firestore trigger", async () => {
    const snap = test.firestore.makeDocumentSnapshot(
      { name: "Test", email: "test@example.com" },
      "users/test-user"
    );
    const wrapped = test.wrap(myFunctions.onUserCreated);
    await wrapped(snap);
    // Assert side effects
  });
});
```

## Integration Testing Patterns

### Test Setup

```javascript
// test/setup.js
const admin = require("firebase-admin");

process.env.FIRESTORE_EMULATOR_HOST = "localhost:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099";
process.env.FIREBASE_STORAGE_EMULATOR_HOST = "localhost:9199";

admin.initializeApp({ projectId: "test-project" });

beforeEach(async () => {
  // Clear Firestore
  const response = await fetch(
    `http://localhost:8080/emulator/v1/projects/test-project/databases/(default)/documents`,
    { method: "DELETE" }
  );
});
```

### CI Configuration

```yaml
# .github/workflows/test.yml
name: Test
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm ci
        working-directory: functions
      - run: npm install -g firebase-tools
      - run: firebase emulators:exec "npm test" --project test-project
        working-directory: functions
```
