# Schedula 📅 

> *A brilliantly optimized, premium Timetable Management App built with Flutter.*

![Version](https://img.shields.io/badge/Version-v1.0.0-blue.svg)
![Flutter](https://img.shields.io/badge/Flutter-SDK_3.10+-02569B?logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)

**Schedula** is a robust and visually stunning cross-platform mobile application tailored to simplify and automate institutional timetable generation. Designed with a rigorous **modern glassmorphism** aesthetic, Schedula offers beautiful animations, deep device integration, and advanced local SQLite caching. 

---

## ✨ Key Features

- **Dynamic Grid Management:** Intelligently configure specific structure periods, breaks ("Lunch After"), and daily spans effortlessly.
- **Faculty & Subject Hub:** Add, update, and actively attach faculty to their respective subjects to ensure zero timetable conflicts.
- **Flawless UI/UX Base:** Constructed completely on polished Glassmorphic backdrops featuring live smooth blur tracking, deeply integrated layout transitions, and seamless Lottie configuration animations.
- **Robust Export Suite:** Designed to produce physical records with ease. One-click functionality to natively generate **PDF** files and strictly formatted **Excel (.xlsx)** data arrays for institutional distribution.
- **Robust Preservation System:** Complete offline capability. Every timetable structure generated is archived safely via custom SQLite modeling natively tracking configurations and subjects.
- **Premium Onboarding & Safe Wiping:** Welcomes users securely into their Institution Profile and offers deep local storage resetting in application settings for absolute privacy.

## 🛠️ Technology Stack

- **Core Framework:** [Flutter](https://flutter.dev) & Dart
- **UI Architecture:** Custom Glassmorphic Elements + `flutter_animate` micro-interactions
- **Typography & Assets:** Custom `google_fonts` (Poppins & Inter) alongside fully tailored Lottie `.json` animations.
- **Native Splash Targeting:** Native Android 12+ standard Splash integration using `flutter_native_splash` to eliminate hard transitions.
- **Underlying Database:** Structured via embedded `sqflite`
- **Output Protocols:** Document compilation using the `pdf`, `screenshot`, and `excel` core packages.

## 🚀 Getting Started

To get a local copy of Schedula up and running, follow these simple steps.

### Prerequisites

Ensure you have the Flutter SDK installed on your system.
* [Flutter SDK Setup](https://docs.flutter.dev/get-started/install)
* Editor: VS Code or Android Studio

### Installation

1. **Clone the repository:**
   ```sh
   git clone https://github.com/your-username/schedula.git
   ```
2. **Navigate strictly to the project dir:**
   ```sh
   cd schedula
   ```
3. **Fetch all foundational Dart packages:**
   ```sh
   flutter pub get
   ```
4. **Run the Application:**
   ```sh
   flutter run
   ```

## 📦 Building for Production

If you wish to compile Schedula completely natively to `.apk` format for distribution to Android devices:

```sh
flutter build apk --release
```
*The output final file will natively sit at `build\app\outputs\flutter-apk\app-release.apk`.*

---
*Developed by Anish Pereira*
