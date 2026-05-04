## Firebase Setup (Android)

The app is now Firestore-ready with in-memory fallback.  
If Firebase config is missing, the app still runs and uses local in-memory data.

### 1) Create Firebase project
- Open Firebase Console
- Create project
- Add Android app with package name from `android/app/build.gradle.kts`
  - current: `com.example.prototype`

### 2) Download config file
- Download `google-services.json`
- Place it at:
  - `android/app/google-services.json`

### 3) Flutter dependencies
Already added:
- `firebase_core`
- `cloud_firestore`

### 4) Run
```bash
flutter pub get
flutter run
```

### Firestore collections used now
- `appointments`
- `notifications`
- `queue_entries`
- `queue_meta` (counter)
- `users` (profile doc: `demo_patient`)

### Notes
- App currently uses demo user doc id: `demo_patient` for profile.
- Queue counter uses `queue_meta/counter.nextNumber`.
