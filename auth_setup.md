# Auth Setup

This guide is specific to the current Margalia codebase in:

- [backend/](/Users/mathewhuffman/FlutterArena/Margalia/backend)
- [app/](/Users/mathewhuffman/FlutterArena/Margalia/app)

It assumes the current platform identifiers already in the repo:

- Android application ID: `com.margalia.margalia_app`
- iOS bundle ID: `com.margalia.margaliaApp`

## 1. Bring Up Local Infrastructure

From the repo root:

```bash
cd /Users/mathewhuffman/FlutterArena/Margalia
docker compose up -d
```

This starts PostgreSQL and Redis for the backend auth/session stack.

## 2. Configure The Backend

Copy the example env:

```bash
cd /Users/mathewhuffman/FlutterArena/Margalia/backend
cp .env.example .env
```

Then edit [backend/.env](/Users/mathewhuffman/FlutterArena/Margalia/backend/.env) so it contains:

```env
NODE_ENV=development
PORT=3000
WEB_ORIGIN=http://localhost:3001
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/margalia
REDIS_URL=redis://localhost:6379
JWT_ACCESS_SECRET=replace-with-a-long-random-secret
JWT_REFRESH_SECRET=replace-with-a-long-random-secret
JWT_ACCESS_TTL_SECONDS=900
JWT_REFRESH_TTL_SECONDS=2592000

# Google web/server client ID from Google Cloud
GOOGLE_CLIENT_ID=

# Apple native iOS audience, usually the bundle ID
APPLE_CLIENT_ID=com.margalia.margaliaApp

# Apple service ID for web and Android flows
APPLE_SERVICE_ID=

# Optional extra Apple audiences if needed, comma-separated
APPLE_ALLOWED_CLIENT_IDS=
```

### Notes

- `GOOGLE_CLIENT_ID` should be your Google Web OAuth client ID. The backend uses it to verify Google ID tokens.
- `APPLE_CLIENT_ID` should usually stay equal to the iOS bundle ID for native Apple sign-in on iPhone/iPad.
- `APPLE_SERVICE_ID` is needed for Apple sign-in on web or Android.
- The backend now accepts multiple Apple audiences, so native iOS plus service-ID-based flows can coexist.

## 3. Configure Google Cloud

Open Google Cloud Console and create OAuth clients for all platforms you care about.

### Android client

Create an Android OAuth client with:

- package name: `com.margalia.margalia_app`
- SHA-1 fingerprint for your debug or release keystore
- SHA-256 fingerprint for the same keystore

You can get the debug keystore fingerprints with:

```bash
keytool -list -v \
  -alias androiddebugkey \
  -keystore ~/.android/debug.keystore \
  -storepass android \
  -keypass android
```

### iOS client

Create an iOS OAuth client with:

- bundle ID: `com.margalia.margaliaApp`

After Google creates the iOS client, it will give you:

- the iOS client ID
- the reversed iOS client ID

Put the reversed iOS client ID into:

- [app/ios/Flutter/Debug.xcconfig](/Users/mathewhuffman/FlutterArena/Margalia/app/ios/Flutter/Debug.xcconfig)
- [app/ios/Flutter/Release.xcconfig](/Users/mathewhuffman/FlutterArena/Margalia/app/ios/Flutter/Release.xcconfig)

Replace:

```text
REPLACE_WITH_GOOGLE_REVERSED_CLIENT_ID
```

with the real reversed client ID.

### Web client

Create a Web OAuth client. Use this client ID in both places:

- [backend/.env](/Users/mathewhuffman/FlutterArena/Margalia/backend/.env) as `GOOGLE_CLIENT_ID`
- [app/env/development.json](/Users/mathewhuffman/FlutterArena/Margalia/app/env/development.json) as `GOOGLE_SERVER_CLIENT_ID`

If you plan to run Flutter web locally, add these to the authorized origins for that web client:

- `http://localhost:3001`
- any production web origin you later use

### Put Google values into the Flutter env file

Edit [app/env/development.json](/Users/mathewhuffman/FlutterArena/Margalia/app/env/development.json):

```json
{
  "APP_ENV": "development",
  "API_BASE_URL": "http://localhost:3000/api",
  "WS_BASE_URL": "http://localhost:3000/live",
  "ENABLE_PREVIEW_AUTH": "false",
  "GOOGLE_CLIENT_ID": "YOUR_GOOGLE_IOS_CLIENT_ID",
  "GOOGLE_SERVER_CLIENT_ID": "YOUR_GOOGLE_WEB_CLIENT_ID",
  "APPLE_SERVICE_ID": "",
  "APPLE_REDIRECT_URL": ""
}
```

## 4. Configure Apple Developer

You need a paid Apple Developer account.

### Native iOS Apple sign-in

In Apple Developer:

1. Open the App ID for `com.margalia.margaliaApp`.
2. Enable `Sign in with Apple`.

In Xcode:

1. Open [app/ios/Runner.xcworkspace](/Users/mathewhuffman/FlutterArena/Margalia/app/ios/Runner.xcworkspace/contents.xcworkspacedata).
2. Select the `Runner` target.
3. Under `Signing & Capabilities`, make sure:
   - your real team is selected
   - `Sign in with Apple` is added
   - `Keychain Sharing` is added

The repo already includes the entitlements files used by secure storage and Apple sign-in:

- [DebugProfile.entitlements](/Users/mathewhuffman/FlutterArena/Margalia/app/ios/Runner/DebugProfile.entitlements)
- [Release.entitlements](/Users/mathewhuffman/FlutterArena/Margalia/app/ios/Runner/Release.entitlements)

### Apple web or Android support

If you also want Apple auth on web or Android:

1. Create an Apple Service ID.
2. Configure `Sign in with Apple` on that Service ID.
3. Add your domains and return URLs.
4. Put the Service ID into:
   - [backend/.env](/Users/mathewhuffman/FlutterArena/Margalia/backend/.env) as `APPLE_SERVICE_ID`
   - [app/env/development.json](/Users/mathewhuffman/FlutterArena/Margalia/app/env/development.json) as `APPLE_SERVICE_ID`

You also need a redirect URL for the browser-based Apple flow. Put it in:

- [app/env/development.json](/Users/mathewhuffman/FlutterArena/Margalia/app/env/development.json) as `APPLE_REDIRECT_URL`

## 5. Start The Backend

Generate Prisma client and push the schema:

```bash
cd /Users/mathewhuffman/FlutterArena/Margalia/backend
npm install
npm run db:generate
npm run db:push
npm run start:dev
```

Quick auth health check:

```bash
curl http://localhost:3000/api/health
```

## 6. Start The Flutter App

```bash
cd /Users/mathewhuffman/FlutterArena/Margalia/app
flutter pub get
flutter run --dart-define-from-file=env/development.json
```

For Chrome specifically:

```bash
flutter run -d chrome --web-port 3001 --dart-define-from-file=env/development.json
```

## 7. What Should Work After Configuration

Once the above is filled in correctly, the current code should support:

- Google sign-in on Android
- Google sign-in on iOS
- Apple sign-in on iOS
- token persistence through secure storage
- session refresh through the backend
- authenticated user fetch through `/api/users/me`

## 8. What Still Needs More Product Work

These are not just console settings; they still need more code work if you want them to be fully production-ready:

- Google sign-in on web
- Apple sign-in on Android callback handling
- Apple sign-in on web callback handling
- full Apple authorization-code exchange and revocation lifecycle

## 9. Fastest Path To First Success

If you want the shortest route to seeing real auth succeed:

1. Configure Google Android.
2. Configure Google iOS plus the reversed client ID in the xcconfig files.
3. Configure the Google Web client ID in backend `.env` and app `development.json`.
4. Configure native Apple sign-in only on iOS.
5. Run the backend.
6. Run the app on a physical iPhone and an Android emulator/device.

That avoids the current web/Android Apple edge cases and gets you to a working real-login baseline fastest.
