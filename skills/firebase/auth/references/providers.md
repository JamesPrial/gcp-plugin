# Firebase Auth Providers Reference

## Email/Password

```javascript
import { createUserWithEmailAndPassword, signInWithEmailAndPassword, sendPasswordResetEmail, sendEmailVerification } from 'firebase/auth';

// Sign up
const { user } = await createUserWithEmailAndPassword(auth, email, password);

// Sign in
const { user } = await signInWithEmailAndPassword(auth, email, password);

// Password reset
await sendPasswordResetEmail(auth, email);

// Email verification
await sendEmailVerification(user);
```

## Google

```javascript
import { GoogleAuthProvider, signInWithPopup, signInWithRedirect } from 'firebase/auth';

const provider = new GoogleAuthProvider();
provider.addScope('profile');
provider.addScope('email');

// Popup (desktop)
const result = await signInWithPopup(auth, provider);

// Redirect (mobile-friendly)
await signInWithRedirect(auth, provider);
```

## GitHub

```javascript
import { GithubAuthProvider, signInWithPopup } from 'firebase/auth';

const provider = new GithubAuthProvider();
provider.addScope('repo');
const result = await signInWithPopup(auth, provider);
```

Setup: Create OAuth app at github.com/settings/developers, add Client ID and Secret in Firebase Console.

## Apple

```javascript
import { OAuthProvider, signInWithPopup } from 'firebase/auth';

const provider = new OAuthProvider('apple.com');
provider.addScope('email');
provider.addScope('name');
const result = await signInWithPopup(auth, provider);
```

## Phone Authentication

```javascript
import { RecaptchaVerifier, signInWithPhoneNumber } from 'firebase/auth';

// Set up reCAPTCHA
const recaptchaVerifier = new RecaptchaVerifier(auth, 'recaptcha-container', {
  size: 'invisible',
});

// Send verification code
const confirmationResult = await signInWithPhoneNumber(auth, phoneNumber, recaptchaVerifier);

// Verify code
const result = await confirmationResult.confirm(verificationCode);
```

## Anonymous Authentication

```javascript
import { signInAnonymously, linkWithCredential, EmailAuthProvider } from 'firebase/auth';

// Sign in anonymously
const { user } = await signInAnonymously(auth);

// Convert to permanent account later
const credential = EmailAuthProvider.credential(email, password);
await linkWithCredential(user, credential);
```

## SAML (Enterprise)

```javascript
import { SAMLAuthProvider, signInWithPopup } from 'firebase/auth';

const provider = new SAMLAuthProvider('saml.my-provider');
const result = await signInWithPopup(auth, provider);
```

Configure SAML provider in Firebase Console > Authentication > Sign-in method > Add new provider.

## OIDC (Enterprise)

```javascript
import { OAuthProvider, signInWithPopup } from 'firebase/auth';

const provider = new OAuthProvider('oidc.my-provider');
const result = await signInWithPopup(auth, provider);
```

## Account Linking

Allow users to link multiple sign-in methods:

```javascript
import { linkWithPopup, GoogleAuthProvider } from 'firebase/auth';

// User is signed in with email/password, link Google
const provider = new GoogleAuthProvider();
await linkWithPopup(user, provider);
```

## Multi-Provider Configuration

Enable providers in Firebase Console > Authentication > Sign-in method:

1. Email/Password - Toggle on
2. Google - Toggle on (auto-configured)
3. GitHub - Add OAuth credentials
4. Apple - Add Service ID
5. Phone - Toggle on
6. Anonymous - Toggle on
7. SAML/OIDC - Add provider configuration
