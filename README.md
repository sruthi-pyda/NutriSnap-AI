<div align="center">
# THAL AI

### Snap a photo of your meal. Get an instant, AI-powered nutritional breakdown.

A cross-platform Flutter app for effortless nutrition and meal tracking — powered by AI meal recognition and a personal AI health advisor.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![GetX](https://img.shields.io/badge/GetX-8A2BE2?style=for-the-badge&logo=&logoColor=white)

![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-lightgrey?style=flat-square)
![Version](https://img.shields.io/badge/version-1.1.1-blue?style=flat-square)
![Made with Flutter](https://img.shields.io/badge/made%20with-Flutter-02569B?style=flat-square&logo=flutter)

</div>

---

## ✨ Overview

**THAL AI** turns meal tracking into a two-second task. Instead of manually logging every ingredient, you take a picture of your plate (your "thali") and the app's AI analyzes it — identifying the food and returning calories, protein, carbs, and fat, item by item.

Beyond scanning, THAL AI builds a personalized nutrition plan from your profile and gives you **Riley**, an AI health advisor you can chat with for guidance tailored to your goals.

> 🎉 **Completely free to use** — no subscriptions, no paywalls, no daily limits.

---

## 🚀 Features

- 📸 **AI Meal Scanning** — Photograph a meal and get a detailed nutritional breakdown per item.
- 🥗 **Nutritional Analysis** — Calories, protein, carbs, and fat computed automatically.
- 🎯 **Personalized Targets** — Daily goals calculated from your body metrics, activity level, and goals (BMR/TDEE based).
- 🤖 **Riley, your AI Health Advisor** — A built-in chatbot that answers nutrition questions using your profile context.
- 📅 **Meal History & Calendar** — Browse everything you've logged, any day.
- 📊 **Daily Dashboard** — Track today's totals against your targets at a glance.
- 🔐 **Multiple Sign-In Options** — Google, Apple, and Email/Password authentication.
- 🧭 **Guided Onboarding** — A friendly flow that captures your details to tailor the experience.
- 🛡️ **Privacy-First** — Explicit consent before any data is sent to the AI service; full account & data deletion supported.
- 🌙 **Polished Dark UI** — A clean, modern dark theme with custom fonts and Lottie animations.
- 📴 **Offline Aware** — Detects connectivity and gracefully handles the no-internet state.

---

## 🛠️ Tech Stack

| Area | Technology |
|------|-----------|
| **Framework** | [Flutter](https://flutter.dev) (Dart SDK `^3.8.1`) |
| **Architecture** | GetX MVC (Model–View–Controller) |
| **State Management** | [GetX](https://pub.dev/packages/get) — reactive observables, DI & routing |
| **Authentication** | Firebase Auth · Google Sign-In · Sign in with Apple · Email/Password |
| **Database** | Cloud Firestore |
| **Backend / AI** | Firebase Cloud Functions · REST AI endpoints (via Dio) |
| **Networking** | [Dio](https://pub.dev/packages/dio) |
| **Local Storage** | [get_storage](https://pub.dev/packages/get_storage) |
| **Config / Secrets** | [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) |
| **UI / UX** | Lottie · flutter_markdown · Font Awesome · table_calendar · cached_network_image |

---

## 🏗️ Architecture

THAL AI follows the **GetX MVC** pattern with clear separation of concerns:

```
lib/
├── main.dart                  # App entry point & bootstrap
├── firebase_options.dart      # Generated Firebase config
└── app/
    ├── bindings/              # GetX dependency injection (lazy controllers)
    ├── controllers/          # Business logic (MealController, RileyController, …)
    ├── models/               # Data models (MealOutput, UserProfile, NutritionTargets)
    ├── services/             # Integrations (auth, image upload, nutrition calc, storage)
    ├── views/                # UI, organized by feature
    │   ├── authentication/   #   Login, register, verification
    │   ├── onboarding/       #   Guided profile setup
    │   ├── home/             #   Scan, breakdown, calendar, Riley chatbot
    │   ├── profile/          #   User profile & settings
    │   └── ai_consent/       #   AI data-sharing consent gate
    ├── routes/               # GetX navigation (app_pages, app_routes)
    └── core/                 # Shared theme, constants, utils, enums
```

**Key components**

| Type | Component | Responsibility |
|------|-----------|----------------|
| Controller | `MealController` | Meal scanning, analysis & dashboard totals |
| Controller | `NutritionController` | Daily nutrition tracking & calculations |
| Controller | `RileyController` | AI health advisor chat |
| Controller | `ProfileController` | User profile management |
| Service | `ImageUploadService` | Sends meal photos to the analysis API |
| Service | `NutritionCalculatorService` | BMR / TDEE target calculations |
| Service | `ProfileStorageService` | User data persistence (Firestore) |

---

## 📦 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.8.1`)
- Xcode (for iOS) and/or Android Studio (for Android)
- A [Firebase](https://firebase.google.com) project

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd thal_ai_clonee
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure environment variables

Secrets and endpoints live in a **gitignored** `.env` file. Copy the template and fill in your values:

```bash
cp .env.example .env
```

```dotenv
# .env
CHAT_API_URL=https://your-ai-endpoint/chat
MEAL_UPLOAD_URL=https://your-ai-endpoint/upload
PRIVACY_POLICY_URL=https://your-domain/privacy-policy
GOOGLE_SERVER_CLIENT_ID=your-google-oauth-server-client-id
```

### 4. Add your Firebase config files

These are **not** included in the repo — add your own:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

### 5. Run the app

```bash
flutter run                 # default device
flutter run -d <device_id>  # specific device
```

---

## 🧰 Useful Commands

```bash
# Analyze code for issues
flutter analyze

# Run tests
flutter test

# Build a shareable release APK (Android)
flutter build apk --release

# Build an Android App Bundle (Play Store)
flutter build appbundle --release

# Build for iOS (TestFlight / App Store)
flutter build ios --release

# Regenerate launcher icons after config changes
flutter pub run flutter_launcher_icons
```

---

## 🎨 Design

THAL AI ships with a considered dark aesthetic:

- **Background:** `#000000` · **Cards:** `#1A1A1A`
- **Typography:** SF Pro Display & Inter
- **Motion:** Lottie animations for delightful loading & feedback states

---

## 🔒 Privacy & Security

- API endpoints and OAuth client IDs are kept out of source control via `.env`.
- Users must explicitly **consent** before any personal data is sent to the third-party AI service.
- Full **account and data deletion** is available in-app.

> **Note:** Bundled `.env` values keep secrets out of git, but they are not hidden from a determined party who decompiles the app. Truly sensitive keys should live behind a backend proxy.

---

## 📱 Platforms

Built with Flutter for **iOS** and **Android** from a single codebase (with `web` and `macOS` build targets scaffolded).

---

## 📄 License

This project is currently distributed without an open-source license — all rights reserved by the author. If you'd like to use or contribute to it, please reach out.

---

<div align="center">

Built by [**Karthikeya Annamraju**](https://github.com/karthikeya-annamraju)

Made with ❤️ and Flutter

</div>
