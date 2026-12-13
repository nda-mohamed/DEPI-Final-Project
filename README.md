# AI-Lingo (DEPI Final Project)

**Digital Egypt Pioneers Initiative (DEPI)**  
**Track:** Cross Platform Mobile Development  

AI-Lingo is a cross-platform language-learning app built with Flutter and Firebase. Learners pick a language, choose a real-life scenario (a café, a hotel, a job interview…) and hold the conversation with an AI tutor, by text or by voice. The tutor corrects mistakes as they go, grades each conversation, and every word the learner saves comes back for review in a spaced-repetition Vocabulary Vault.

---

## Table of Contents

- [Core Features](#core-features)
- [App Flow](#app-flow)
- [Architecture and Project Structure](#architecture-and-project-structure)
- [Technology Stack](#technology-stack)
- [System Requirements](#system-requirements)
- [Configuration Instructions](#configuration-instructions)
- [Installation and Execution Guide](#installation-and-execution-guide)
- [Data Persistence and Assets](#data-persistence-and-assets)
- [Testing and Known Issues](#testing-and-known-issues)

---

## Core Features

1. **Splash, Onboarding, and Authentication**
   - Animated splash screen with greetings in several languages, then a three-page onboarding flow.
   - Email/password sign-up with email verification, login, password reset, **Google Sign-In**, profile updates, and account deletion, all through Firebase Authentication (`AuthCubit`).
2. **Learning Language and App Language**
   - Learn **Spanish, English or French** (`LearningLanguageCubit`). Twelve more languages are shown as *Coming soon* and cannot be picked yet.
   - The whole interface switches between **English and Arabic** (right-to-left) with `easy_localization`. All Arabic text is Modern Standard Arabic.
   - Each learning language keeps its own scenarios, chat history and saved words.
3. **Scenario-Based Learning**
   - Six scenarios per language from CEFR `A1` to `B1`: café, hotel, directions, shopping, pharmacy and job interview.
   - Each scenario shows its city, duration, XP reward, a three-step mission and key phrases, plus search on the home screen.
4. **AI Tutor Chat** (`ChatScreen`, `AiTutorService`)
   - Powered by Google Gemini through **Firebase AI Logic**, protected by **Firebase App Check**.
   - One prompt with three modes:
     - **Role-play:** the tutor plays a character (e.g. Emma the barista) and keeps the dialogue going, adding one short tip under each learner message that has a mistake.
     - **Helper:** when the learner writes in Arabic (or another language), the tutor answers in that language to explain or translate.
     - **Quiz:** "test me" / "اختبرني" starts short translation tasks, each marked right or wrong with an explanation.
   - Falls back to scripted replies when there is no internet.
   - A **Free conversation** mode lets learners talk about anything outside the scenarios.
5. **Tap-to-Translate Words** (`WordTranslator`)
   - Every word in a tutor message can be tapped to show its meaning (English and Arabic), pronunciation and part of speech, hear it, and save it to the Vault.
   - The bundled dictionary answers first; other words are translated by the AI using the sentence they came from, and results are cached.
6. **Voice Practice** (`VoiceCallScreen`)
   - Speak instead of typing with `speech_to_text`; the tutor answers aloud with `flutter_tts` in the accent of the learning language.
   - A keyboard button opens a "Type a reply" dialog. A finished call is saved as a chat that can be read and continued.
7. **Conversation Results** (`ResultsScreen`, `ChatEvaluator`)
   - After a conversation, the AI grades only the learner's lines: a score out of 100, vocabulary, grammar and fluency marks, strengths, mistakes to work on, and XP earned.
8. **Chat History**
   - Every conversation is saved and listed under **Recent** in the Chats tab.
   - Long-press a chat to **pin** it to the top of the list (with a pin icon) or **delete** it after a confirmation.
9. **Vocabulary Vault** (`VocablaryVault`, `VaultCubit`, `ReviewCubit`)
   - One Vault per learning language, with *All*, *Learning* and *Mastered* filters and word counts.
   - **Smart review** flashcards with spaced repetition: *Again* (back in 1 minute, strength −1), *Hard* (tomorrow), *Easy* (in 4 days, strength +1). A word at strength 5/5 is mastered.
   - Word details screen with strength and next review date.
   - **Swipe a word to the left** to remove it, with **Undo** for a few seconds.
10. **Profile and Progress** (`ProfileTap`, `ProgressStore`)
    - Real day streak, total XP, saved words, and a weekly chart of minutes practised.
    - Achievements that stay locked until earned: first chat, 7-day streak, 10 saved words, all 6 scenarios.
    - Edit profile, change the learning language and the app language, change password, log out, and delete the account.

---

## App Flow

```text
Splash → Onboarding → Sign up / Log in (email or Google) → Verify email
       → Choose a language → Home: pick a scenario → Chat or voice call with the tutor
       → Results → Saved words reviewed in the Vault → Progress on the Profile
```

---

## Architecture and Project Structure

AI-Lingo separates presentation widgets, Cubit state management, and data/services:

```text
DEPI-Final-Project/
├── assets/
│   ├── data/
│   │   ├── en/ es/ fr/          # Per-language scenarios, conversations, chat_cafe and dictionary JSON
│   │   └── user.json            # Sample learner profile
│   ├── images/                  # Auth, onboarding, splash, tutor and scenario images
│   └── translations/            # UI strings (en.json, ar.json)
├── lib/
│   ├── auth/                    # AuthCubit, auth screens/widgets, firebase_options.dart
│   ├── core/                    # Colors, images, spacing, routes, theme, shared widgets
│   ├── data/
│   │   ├── firebase_ai/         # AiTutorService, ChatEvaluator, WordTranslator (Gemini)
│   │   ├── learning/            # DataRepository, LearningLanguageCubit, language helpers
│   │   ├── models/              # Scenario, ChatMessage, WordDefinition, ChatRecord + ChatHistory
│   │   ├── progress/            # ProgressStore: practice log, streak, XP, weekly minutes
│   │   └── saved_words.dart     # Saved words (ValueNotifier + SharedPreferences)
│   ├── ui/
│   │   ├── intro/               # SplashScreen, OnBoardingScreen, LanguageScreen
│   │   └── home_screen/
│   │       ├── home_navigator.dart
│   │       └── taps/
│   │           ├── learn_tap/   # Scenarios, scenario details, chat, voice call, results
│   │           ├── chat_tap/    # Free conversation + recent chats (pin / delete)
│   │           ├── vault_tap/   # Vault, review, word details, spaced-repetition store
│   │           └── profile_tap/ # Profile, progress, achievements, settings
│   └── main.dart                # Firebase + App Check init, EasyLocalization, BlocProviders
├── test/
│   ├── progress_store_test.dart # Streak, XP and weekly-minutes tests
│   └── widget_test.dart         # Default Flutter template test
├── AI-Lingo_DEPI_Project_Documentation.pdf
└── pubspec.yaml
```

---

## Technology Stack

| Layer | Technology / Package | Version |
| :--- | :--- | :--- |
| Framework & Language | Flutter / Dart SDK | Dart `^3.9.2` |
| State Management | `flutter_bloc` (Cubit), `equatable` | `^9.1.1`, `^3.0.0` |
| Authentication | `firebase_core`, `firebase_auth`, `google_sign_in` | `^5.1.0`, `^7.0.1`, `^7.2.0` |
| AI | `firebase_ai` (Gemini via Firebase AI Logic), `firebase_app_check` | `^5.2.0`, `^0.5.2` |
| Local Persistence | `shared_preferences` | `^2.5.6` |
| Speech & Audio | `flutter_tts`, `speech_to_text` | `^4.2.5`, `^7.5.0` |
| Localization & Typography | `easy_localization`, `google_fonts` | `^3.0.8`, `^8.1.0` |
| Navigation & UI | `animated_notch_bottom_bar`, `go_router`, `cupertino_icons` | `^1.0.4`, `^18.1.4`, `^1.0.8` |
| Utilities & Splash | `share_plus`, `flutter_native_splash` | `^13.3.1`, `^2.4.7` |
| Linting & Testing | `flutter_lints`, `flutter_test` | `^5.0.0` |

---

## System Requirements

### Software Requirements
- **Flutter SDK:** Stable channel compatible with Dart SDK `^3.9.2`
- **Java / JDK:** Java 11 (required by `android/app/build.gradle.kts` with Android core library desugaring enabled)
- **Android Build Environment:** Android Studio, Android SDK, and Gradle
- **iOS Build Environment (macOS only):** Xcode and CocoaPods
- **Supported Target Platforms:** Android and iOS

### Hardware Requirements
- Development machine with at least 8 GB RAM (16 GB recommended for emulators)
- Android/iOS device or emulator with internet access (Firebase Authentication and the AI tutor) and a microphone (voice practice)

---

## Configuration Instructions

1. **Firebase**
   - Android uses `android/app/google-services.json`; Flutter uses `lib/auth/firebase_options.dart` (`DefaultFirebaseOptions.currentPlatform`).
   - To connect your own Firebase project:
     - enable **Email/Password** and **Google** sign-in in Authentication;
     - enable **Firebase AI Logic** (Gemini Developer API);
     - register the app in **App Check** (debug provider for local builds);
     - regenerate the config files with the FlutterFire CLI:
       ```bash
       flutterfire configure
       ```
   - The Gemini model name is set in `AiTutorService.modelName`. No API key is stored in the app.
2. **Android Permissions**
   - Allow microphone access when the voice call asks for it.
3. **Localization and Content**
   - UI strings: `assets/translations/en.json` and `assets/translations/ar.json` (Arabic in Modern Standard Arabic).
   - Learning content: `assets/data/en/`, `assets/data/es/` and `assets/data/fr/`.

---

## Installation and Execution Guide

1. **Clone the repository:**
   ```bash
   git clone https://github.com/nda-mohamed/DEPI-Final-Project.git
   cd DEPI-Final-Project
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app on a connected device or emulator:**
   ```bash
   flutter run
   ```

4. **Build a release Android APK:**
   ```bash
   flutter build apk --release
   ```
   The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

5. **Build for iOS (macOS only):**
   ```bash
   flutter build ios --release
   ```

---

## Data Persistence and Assets

All learner data is stored on the device with `SharedPreferences`:

| Data | Key | Content |
| :--- | :--- | :--- |
| Learning language | `learning_language` | `'es'`, `'en'` or `'fr'` (default `'es'`) |
| Saved words | `hablo.saved_words` | JSON list of `WordDefinition` (word, pronunciation, translations, part of speech, language) |
| Review progress | `vault.progress` | Strength and next review date per word (`language\|word`) |
| Chat history | `chat_history` | Saved conversations (`ChatRecord`) per language |
| Pinned chats | `chat_pinned` | IDs of pinned chats |
| Practice log | `progress.sessions` | One entry per chat, call or review: date, language, scenario, XP, seconds |

Scenario, conversation and dictionary content is loaded from the bundled JSON assets through `DataRepository(languageCode)`.

---

## Testing and Known Issues

### Running Static Analysis and Tests
```bash
flutter analyze
flutter test
```

`test/progress_store_test.dart` covers streaks, XP and weekly minutes.

### Current Known Issues
1. **Start screen:** `initialRoute` in `lib/main.dart` opens `HomeNavigator` directly, so the splash, onboarding and login screens are skipped and the login state is not checked on launch.
2. **Sign-up error codes (`lib/auth/auth_cubit/auth_cubit.dart`):** `signUp()` compares `e.code` with translated strings instead of the Firebase codes `'weak-password'` and `'email-already-in-use'`.
3. **Delete account:** asks for the account password, so it does not work for accounts created with Google Sign-In.
4. **Login screen:** *Remember me* is not used yet, and the "14-day streak" subtitle is fixed text.
5. **Device-only data:** saved words, chats and progress are not synced to the account, so they do not follow the user to another phone.
6. **Starter widget test (`test/widget_test.dart`):** still the default Flutter counter test, which fails.
