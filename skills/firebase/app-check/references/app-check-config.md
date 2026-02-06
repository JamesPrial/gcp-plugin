# Firebase App Check Provider Configuration Reference

## reCAPTCHA Enterprise (Web)

### Setup

1. Enable reCAPTCHA Enterprise API in Google Cloud Console
2. Create a reCAPTCHA Enterprise key (score-based)
3. Register the key in Firebase Console > App Check

### Client Code

```javascript
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from "firebase/app-check";

const appCheck = initializeAppCheck(app, {
  provider: new ReCaptchaEnterpriseProvider("SITE_KEY"),
  isTokenAutoRefreshEnabled: true,
});
```

### Verification

reCAPTCHA Enterprise assigns a score (0.0 to 1.0) to each request. Firebase App Check uses this to determine if the request is from a genuine user.

## App Attest (iOS)

### Setup

1. Enable App Attest in Apple Developer Portal
2. Add the App Attest capability to your Xcode project
3. Register in Firebase Console > App Check

### Swift Code

```swift
import FirebaseAppCheck

let providerFactory = AppAttestProviderFactory()
AppCheck.setAppCheckProviderFactory(providerFactory)
```

## Play Integrity (Android)

### Setup

1. Link your Google Play Developer account
2. Enable Play Integrity API
3. Register in Firebase Console > App Check

### Kotlin Code

```kotlin
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory

FirebaseApp.initializeApp(this)
FirebaseAppCheck.getInstance().installAppCheckProviderFactory(
    PlayIntegrityAppCheckProviderFactory.getInstance()
)
```

## Debug Provider (Development)

### Web

```javascript
// Add before Firebase initialization
if (process.env.NODE_ENV === "development") {
  self.FIREBASE_APPCHECK_DEBUG_TOKEN = true;
  // Or use a specific token:
  // self.FIREBASE_APPCHECK_DEBUG_TOKEN = "YOUR_DEBUG_TOKEN";
}
```

### iOS

```swift
#if DEBUG
let providerFactory = AppCheckDebugProviderFactory()
AppCheck.setAppCheckProviderFactory(providerFactory)
#else
let providerFactory = AppAttestProviderFactory()
AppCheck.setAppCheckProviderFactory(providerFactory)
#endif
```

### Android

```kotlin
if (BuildConfig.DEBUG) {
    FirebaseAppCheck.getInstance().installAppCheckProviderFactory(
        DebugAppCheckProviderFactory.getInstance()
    )
}
```

### Register Debug Token

1. Run your app in debug mode
2. Copy the debug token from the console output
3. Go to Firebase Console > App Check > Apps
4. Click "Manage debug tokens"
5. Add the debug token

## Custom Provider

For platforms not covered by built-in providers:

```javascript
import { CustomProvider, initializeAppCheck } from "firebase/app-check";

const customProvider = new CustomProvider({
  getToken: async () => {
    // Call your server to get an App Check token
    const response = await fetch("/api/app-check-token");
    const { token, expireTimeMillis } = await response.json();
    return { token, expireTimeMillis };
  },
});

const appCheck = initializeAppCheck(app, {
  provider: customProvider,
  isTokenAutoRefreshEnabled: true,
});
```

### Server-Side Token Minting

```javascript
const admin = require("firebase-admin");

app.post("/api/app-check-token", async (req, res) => {
  // Verify the request is from a legitimate client
  // (use your own verification logic)

  const appCheckToken = await admin.appCheck().createToken("APP_ID");
  res.json({
    token: appCheckToken.token,
    expireTimeMillis: appCheckToken.ttlMillis + Date.now(),
  });
});
```

## Enforcement Checklist

1. Enable App Check for your app (monitoring mode)
2. Wait for metrics to show percentage of verified requests
3. Aim for >95% verified requests before enforcing
4. Enable enforcement service by service
5. Monitor for increased error rates after enforcement
6. Provide fallback UX for blocked requests
