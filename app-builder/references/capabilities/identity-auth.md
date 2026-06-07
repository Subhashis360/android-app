# identity-auth

Sign-in, passkeys, biometrics, secure credential storage.

## Stack

- **Expo:** `expo-auth-session` (OAuth/OIDC PKCE), `expo-apple-authentication`, Google Sign-In (`@react-native-google-signin/google-signin`), `expo-local-authentication` (biometric/device credential), `expo-secure-store` (Keystore-backed token storage), `expo-web-browser`.
- **Native (Compose):** Credential Manager (`androidx.credentials`) for passkeys (WebAuthn/FIDO2) + password + Sign-in-with-Google, `BiometricPrompt` (`androidx.biometric`), Android Keystore, EncryptedSharedPreferences/DataStore.
- **Backends:** Firebase Auth, Supabase Auth, Auth0, Clerk — wrap behind the service.

## Permissions

`USE_BIOMETRIC`. Internet for OAuth. Deep-link `scheme` (already set) for the auth redirect.

## Pattern

- `AuthService` (contract): `signIn(provider)`, `signOut()`, `session$`, `biometricUnlock()`. `useAuthStore` holds `{ user, status }`. Mock signs in a fake user instantly so gated flows, onboarding, and profile build without a backend.
- Tokens in SecureStore/Keystore — never AsyncStorage/MMKV plaintext. Refresh-token rotation; auto-refresh on 401.
- Passkeys via Credential Manager: register + authenticate; fall back to password/OTP. Biometric gate on app open (optional, user setting).
- **Conditional navigation:** swap the start route on `isLoggedIn` (auth stack vs app tabs); handle first-run onboarding.

## Gotchas

- OAuth redirect must match the registered scheme/redirect URI exactly. Verified email / verification deep links need the synthetic back stack handled.
- `expo-local-authentication` only confirms a biometric locally — it is NOT auth to your server; still need real tokens.
- Wipe secrets on sign-out; handle account deletion (Play policy).
