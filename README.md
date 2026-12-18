# InduSafe HMI — Inclusive Industrial Monitoring (Flutter app)

A mobile human-machine interface for monitoring industrial machines: live sensor data, alerts and history, designed to stay usable for operators with different needs — offline, bilingual and voice-enabled.

> The platform also includes a React web dashboard and a Node.js/Express API. This repository contains the **Flutter mobile app**.

## Features
- **Live machine dashboard** — refreshes every 5 seconds
- **Temperature graph** and alert history
- **Bilingual UI** — Tamil / English toggle
- **Voice alerts** using text-to-speech
- **Offline mode** — cached data stays available without a connection
- **Dark / light theme**, remembered between launches
- **Operator and manager** role views
- **Email alert** sending

## Tech stack
Flutter · Dart · REST API (Node.js / Express backend) · Text-to-Speech

## Getting started

1. **Start the backend** (Node.js/Express):
   ```bash
   cd backend
   npm install
   node server.js
   ```
2. **Point the app at your backend** in `lib/services/api_service.dart`:
   - Android emulator: keep `http://10.0.2.2:5000/api` (default)
   - Real phone on the same Wi-Fi: use `http://<your-PC-IP>:5000/api` (find it with `ipconfig`)
3. **Run the app:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```
4. **Build an APK:**
   ```bash
   flutter build apk --release
   ```
   Output: `build/app/outputs/flutter-apk/app-release.apk`

## Build notes
Android Gradle Plugin 8.6.0 · Kotlin 2.1.0 · Gradle 8.7 · Java 17 with core library desugaring.

---
Part of my work — see more at [jagadishj.netlify.app](https://jagadishj.netlify.app/).
