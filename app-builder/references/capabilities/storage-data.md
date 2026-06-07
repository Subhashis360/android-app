# storage-data

Local databases, key-value, files, encrypted storage, sync.

## Stack

- **Expo/RN:** `expo-sqlite` (SQLite, supports Drizzle ORM), `op-sqlite` (fast), WatermelonDB (reactive, large datasets), `react-native-mmkv` (fast KV), `@react-native-async-storage/async-storage`, `expo-file-system` (files, downloads, SAF-style access), `expo-secure-store` (Keystore). Server sync via TanStack Query + a `RemoteService`.
- **Native (Compose):** Room (`androidx.room`, Flow DAOs), DataStore (Preferences + Proto), `SQLiteOpenHelper`, Storage Access Framework (`ACTION_OPEN_DOCUMENT`), EncryptedSharedPreferences, `FileProvider`.

## Permissions

Scoped storage by default (no broad `READ/WRITE_EXTERNAL_STORAGE` on modern Android) — use SAF / MediaStore / the photo picker. `MANAGE_EXTERNAL_STORAGE` only for file-manager-class apps (Play-restricted).

## Pattern

- Repository pattern: a typed `XRepository` over the DB with reactive queries (Flow / live queries / WatermelonDB observers) so UI updates automatically. Migrations versioned. Mock repo = in-memory list so the app builds before the DB exists.
- KV (MMKV) for small fast settings/flags; SQLite/Room for relational/large; SecureStore/Keystore for secrets.
- Offline-first: write local, queue sync, reconcile (last-write-wins or CRDT) when online; expose sync status.

## Gotchas

- Run migrations on a background thread; test in-memory SQLite to catch engine differences.
- Encrypt sensitive DBs (SQLCipher) — MMKV/AsyncStorage are plaintext.
- Use `FileProvider` for sharing files; never expose `file://` URIs (FileUriExposedException).
