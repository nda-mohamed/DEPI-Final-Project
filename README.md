# AI-Lingo (DEPI Final Project)

**Digital Egypt Pioneers Initiative (DEPI)**  
**Track:** Cross Platform Mobile Development  
**Branch:** `dev/merge_all`  
**Repository:** https://github.com/nda-mohamed/DEPI-Final-Project/tree/dev/merge_all

AI-Lingo is a cross-platform language-learning mobile application built with Flutter and Dart. It enables learners to select a target language, explore categorized real-life scenarios, practice interactive text and voice conversations, and save useful vocabulary locally in a persistent Vocabulary Vault.

---

## Table of Contents

- [Core Features](#core-features)
- [Architecture and Project Structure](#architecture-and-project-structure)
- [Technology Stack](#technology-stack)
- [System Requirements](#system-requirements)
- [Configuration Instructions](#configuration-instructions)
- [Installation and Execution Guide](#installation-and-execution-guide)
- [Data Persistence and Assets](#data-persistence-and-assets)
- [Testing and Known Issues](#testing-and-known-issues)
- [Project Team](#project-team)
- [Documentation](#documentation)

---

## Core Features

1. **Splash, Onboarding, and Authentication**
   - Branded native splash screen (`flutter_native_splash`) and multi-page onboarding flow.
   - Email/password registration, login, email verification, password reset, profile updates, and account deletion powered by Firebase Authentication (`AuthCubit`).
2. **Learning Personalization and Localization**
   - Target learning language selection (`en` English, `es` Spanish, `fr` French) persisted via `LearningLanguageCubit`.
   - Bilingual application UI localization (`en` and `ar`) powered by `easy_localization`.
3. **Scenario-Based Learning**
   - Categorized scenarios loaded per target language with CEFR levels (`A1`, `A2`, `B1`, `B2`), estimated duration, XP rewards, missions, and key phrases.
4. **Interactive Chat and Voice Practice**
   - Scenario-linked chat screen (`ChatScreen`) with tappable words that open a `WordPopup` showing translation, pronunciation, part of speech, and one-tap saving.
   - Voice conversation screen (`VoiceCallScreen`) using `speech_to_text` for dictation and `flutter_tts` for spoken replies.
5. **Vocabulary Vault**
   - Dedicated Vocabulary Vault (`VocablaryVault` and `VaultCubit`) with category filtering, audio pronunciation playback (`flutter_tts`), and local persistence across app restarts (`SavedWords`).
6. **Profile and Settings**
   - User profile management, UI language switcher (`en`/`ar`), account editing dialogs, and logout.

---

## Architecture and Project Structure

AI-Lingo separates presentation widgets, Cubit/BLoC state management, and data repositories:

```text
DEPI-Final-Project/
├── assets/
│   ├── data/
│   │   ├── en/                  # English scenarios, chat_cafe, dictionary JSON
│   │   ├── es/                  # Spanish scenarios, chat_cafe, dictionary JSON
│   │   ├── fr/                  # French scenarios, chat_cafe, dictionary JSON
│   │   └── user.json            # Sample learner profile metrics
│   ├── images/                  # Auth, onboarding, splash, and avatar assets
│   └── translations/            # UI localization files (ar.json, en.json)
├── lib/
│   ├── auth/                    # AuthCubit, AuthState, auth screens, and form widgets
│   ├── core/
│   │   ├── app_color/           # AppColor palette tokens
│   │   ├── app_images/          # Asset path constants
│   │   ├── app_spacing/         # Layout spacing constants
│   │   ├── routes/              # AppRoutes enum
│   │   ├── theme/               # AppTheme and AppTextStyles (Plus Jakarta Sans)
│   │   └── widgets/             # Shared reusable buttons, badges, and chips
│   ├── data/
│   │   ├── learning/            # DataRepository, LearningLanguageCubit, options
│   │   ├── mock/                # Mock helper data
│   │   ├── models/              # Scenario, ChatMessage, WordDefinition, Conversation
│   │   └── saved_words.dart     # ValueNotifier + SharedPreferences vault persistence
│   ├── ui/
│   │   ├── intro/               # SplashScreen, OnBoardingScreen, LanguageScreen
│   │   └── home_screen/         # HomeNavigator + Learn, Chat, Vault, and Profile tabs
│   ├── firebase_options.dart    # Generated FlutterFire configuration (Android/iOS)
│   └── main.dart                # Firebase init, EasyLocalization, MultiBlocProvider
├── test/
│   └── widget_test.dart         # Starter widget test file
├── DEPI-Document-1.pdf          # Planning, Literature Review, and Requirements document
└── pubspec.yaml                 # Package dependencies and asset declarations
```

---

## Technology Stack

| Layer | Technology / Package | Version |
| :--- | :--- | :--- |
| Framework & Language | Flutter / Dart SDK | Dart `^3.9.2` |
| State Management | `flutter_bloc` (Cubit), `equatable` | `^9.1.1`, `^3.0.0` |
| Authentication | `firebase_core`, `firebase_auth` | `^5.1.0`, `^7.0.1` |
| Local Persistence | `shared_preferences` | `^2.5.6` |
| Speech & Audio | `flutter_tts`, `speech_to_text` | `^4.2.5`, `^7.5.0` |
| Localization & Typography | `easy_localization`, `google_fonts` | `^3.0.8`, `^8.1.0` |
| Navigation & UI | `go_router`, `animated_notch_bottom_bar`, `cupertino_icons` | `^18.1.4`, `^1.0.4`, `^1.0.8` |
| Utilities & Splash | `share_plus`, `flutter_native_splash` | `^13.3.1`, `^2.4.7` |
| Linting & Testing | `flutter_lints`, `flutter_test` | `^5.0.0` |

---

## System Requirements

### Software Requirements
- **Flutter SDK:** Stable channel compatible with Dart SDK `^3.9.2`
- **Java / JDK:** Java 11 (required by `android/app/build.gradle.kts` with Android core library desugaring enabled)
- **Android Build Environment:** Android Studio, Android SDK, and Gradle
- **iOS Build Environment (macOS only):** Xcode and CocoaPods
- **Supported Target Platforms:** Android and iOS (`firebase_options.dart` is configured for Android and iOS)

### Hardware Requirements
- Development machine with at least 8 GB RAM (16 GB recommended for Android/iOS emulators)
- Physical Android/iOS device or emulator with network access (for Firebase Authentication) and microphone support (for `speech_to_text` in `VoiceCallScreen`)

---

## Configuration Instructions

1. **Firebase Configuration**
   - Android uses `android/app/google-services.json` and the `com.google.gms.google-services` Gradle plugin.
   - Flutter initialization uses `lib/firebase_options.dart` (`DefaultFirebaseOptions.currentPlatform`).
   - If connecting your own Firebase project, enable **Email/Password** sign-in in the Firebase Console and regenerate `lib/firebase_options.dart` and `google-services.json` using the FlutterFire CLI:
     ```bash
     flutterfire configure
     ```
2. **Android Permissions**
   - Ensure microphone/audio recording permissions are granted on the test device when prompted by `speech_to_text`.
3. **Localization Assets**
   - UI strings are stored in `assets/translations/en.json` and `assets/translations/ar.json`.
   - Target language content is stored in `assets/data/en/`, `assets/data/es/`, and `assets/data/fr/`.

---

## Installation and Execution Guide

1. **Clone the repository (`dev/merge_all` branch):**
   ```bash
   git clone -b dev/merge_all https://github.com/nda-mohamed/DEPI-Final-Project.git
   cd DEPI-Final-Project
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application locally on a connected device or emulator:**
   ```bash
   flutter run
   ```

4. **Build a release Android APK:**
   ```bash
   flutter build apk --release
   ```
   The compiled APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

5. **Build for iOS (macOS only):**
   ```bash
   flutter build ios --release
   ```

---

## Data Persistence and Assets

- **Learning Language Preference:** Stored in `SharedPreferences` under key `learning_language` (`'en'`, `'es'`, or `'fr'`, defaulting to `'es'`).
- **Saved Vocabulary Vault:** Stored in `SharedPreferences` under key `hablo.saved_words` as a JSON array of `WordDefinition` objects (`word`, `pronunciation`, `translation`, `partOfSpeech`).
- **Scenario & Dictionary Data:** Loaded from bundled JSON assets via `DataRepository(languageCode)` (`scenarios.json`, `chat_cafe.json`, `dictionary.json`).
- **Conversation Prototype:** `ChatScreen` and `VoiceCallScreen` currently run against bundled scenario data and local reply rules while preparing the integration contract for external AI API requests.

---

## Testing and Known Issues

### Running Static Analysis and Tests
```bash
flutter analyze
flutter test
```

### Current Known Issues (Codebase Audit)
1. **Duplicate Route Key (`lib/main.dart`):** `AppRoutes.VerifyScreen.name` is registered twice in `MaterialApp.routes`, overwriting `VerifyScreen` with `LanguageScreen` instead of registering `AppRoutes.LanguageScreen.name`.
2. **Firebase Sign-Up Error Code Comparison (`lib/auth/auth_cubit/auth_cubit.dart`):** `signUp()` compares `e.code` against localized `.tr()` strings rather than raw Firebase codes (`'weak-password'` and `'email-already-in-use'`).
3. **Hardcoded Speech Locale (`voice_call_screen.dart`, `vault_cubit.dart`):** `FlutterTts` and `SpeechToText` currently use `'es-ES'` rather than mapping dynamically from `LearningLanguageCubit.state`.
4. **Starter Widget Test (`test/widget_test.dart`):** Still contains the default Flutter counter smoke test and should be replaced with unit and widget tests for `AuthCubit`, `LearningLanguageCubit`, `DataRepository`, and `SavedWords`.

---

## Documentation

- **Project Planning, Literature Review, and Requirements:** See [DEPI-Document-1.pdf](DEPI-Document-1.pdf) in the repository root.
