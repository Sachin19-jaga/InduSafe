# InduSafe HMI — Flutter App (v4 Fixed)

## ✅ What's Fixed in This Version
- AGP updated to 8.6.0
- Kotlin updated to 2.1.0  
- Gradle updated to 8.7
- Java 17 + core desugaring enabled
- AndroidManifest fixed (v2 embedding, no missing mipmap)
- MainActivity.java fixed (v2 embedding)
- pubspec.yaml cleaned (no missing asset references)
- No notification_service.dart dependency
- _SettingRow properly defined in dashboard_screen.dart

## 🚀 How to Run

### Step 1 — Start your backend
```
cd your-indusafe-hmi/backend
npm install
node server.js
```

### Step 2 — Set your PC IP in api_service.dart
Open: `lib/services/api_service.dart`
- Android emulator: keep `http://10.0.2.2:5000/api` (default)
- Real phone on WiFi: change to `http://192.168.X.X:5000/api` (get IP via `ipconfig`)

### Step 3 — Run the app
```
flutter clean
flutter pub get
flutter run
```

### Step 4 — Build APK
```
flutter build apk --release
```
APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## 📱 Features
- Live machine dashboard (polls every 5s)
- Dark/Light mode (persisted)
- Tamil/English toggle
- Voice alerts (TTS)
- Temperature graph
- Alert history
- Operator/Manager role view
- Email alert sending
- Offline mode (cached data)
