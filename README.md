• <div align="center">

# Aflaosi

**Cross-Platform for Shopping, Direct Auction, Reverse-Auction & E-Commerce Marketplace**

[![Website](https://img.shields.io/badge/Website-aflaosi.com-0A66C2?style=flat-square)](https://aflaosi.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%3E%3D3.4.0%20%3C4.0.0-0175C2?style=flat-square&logo=dart)](https://dart.dev)
[![Version](https://img.shields.io/badge/Version-2.0.4%2B42-success?style=flat-square)]()
[![License](https://img.shields.io/badge/License-Proprietary-lightgrey?style=flat-square)]()

*Developed and maintained by **Gilbert Grunitzky***

</div>

---

## Overview

**Aflaosi** (`aflaosi.com`) is a multi-platform commerce, direct auction and reverse-auction application built with Flutter. It connects buyers with verified merchants and field partners—enabling consumers to browse curated catalogs or publish purchase requests for real-time competitive bidding, while equipping sellers with live order management, location services, and instant customer communication.

---

## Table of Contents

- [Core Features](#core-features)
- [Technology Stack](#technology-stack)
- [Project Assets](#project-assets)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Quality Assurance & Testing](#quality-assurance--testing)
- [Build & Deployment](#build--deployment)
- [Support & Contact](#support--contact)

---

## Core Features

- **Reverse-Auction & Marketplace Engine:** Interactive product carousels, merchant ratings (`flutter_rating_bar`), search autocomplete (`flutter_typeahead`), and real-time bidding workflows complete with audio feedback.
- **Real-Time Messaging & Event Streaming:** Low-latency bidirectional communication powered by WebSockets (`socket_io_client`, `web_socket_channel`), including voice recording and waveform playback (`record`, `audio_waveforms`, `just_audio`).
- **Authentication & Security:** Multi-method authentication via Firebase Auth, OTP verification (`pinput`), and deterministic user avatars (`multiavatar`).
- **Location, Mapping & Verification:** Integrated Google Maps (`google_maps_flutter`), geolocation tracking (`geolocator`), and QR code generation/scanning (`qr_flutter`, `mobile_scanner`) for order handoffs and merchant verification.
- **Multi-Channel Notifications:** Push notifications via Firebase Cloud Messaging (`firebase_messaging`), local system alerts (`flutter_local_notifications`), and transactional email support (`mailer`).
- **Cross-Platform Routing & Deep Linking:** Declarative URL-based navigation (`go_router`), universal/app deep links (`app_links`), and embedded web views (`webview_flutter`).

---

## Technology Stack

| Layer | Technologies & Packages |
| :--- | :--- |
| **Framework & Language** | Flutter, Dart SDK `>=3.4.0 <4.0.0` |
| **Backend & Cloud** | Firebase Core (`^4.4.0`), Cloud Firestore (`^6.1.2`), Firebase Auth (`^6.1.4`), Firebase Messaging (`^16.1.1`) |
| **State Management** | GetX (`get`), Provider (`provider`), Equatable (`equatable`) |
| **Navigation** | GoRouter (`go_router`), App Links (`app_links`), URL Launcher (`url_launcher`) |
| **Real-Time & Networking** | Socket.IO Client (`socket_io_client`), WebSocket Channel (`web_socket_channel`) |
| **Location & Hardware** | Google Maps (`google_maps_flutter`), Geolocator (`geolocator`), Mobile Scanner (`mobile_scanner`), Image Picker (`image_picker`) |
| **Media & UI** | Flutter SVG (`flutter_svg`), Animations (`animations`), Carousel Slider (`carousel_slider`), Audioplayers / Just Audio / Record |

---

## Project Assets

Registered static assets bundled with the application (`pubspec.yaml`):

```text
assets/
└── icon/
    ├── app_icon.png          # Primary launcher & adaptive icon (Android, iOS, Web)
    ├── Star_filled.svg       # Rating & review vector asset
    ├── whatsapp.jpg          # External support/contact integration asset
    └── sounds/
        └── bid_sound.mp3     # Real-time auction bid notification audio
```

---

## Prerequisites

Ensure the following tools and credentials are configured in your development environment:

- **Flutter SDK** compatible with Dart `>=3.4.0 <4.0.0`
- **Firebase CLI & FlutterFire CLI** configured for the target Firebase project
- **Google Maps Platform API Key** (with Maps SDK for Android, Maps SDK for iOS, and Maps JavaScript API enabled)
- **Platform Tooling:** Xcode (for iOS builds) and Android Studio / Android SDK (for Android builds)

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/grunitzky-gilbert/aflaosi.git 
   cd aflaosi
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure environment & Firebase credentials**
   - Place `google-services.json` in `android/app/`.
   - Place `GoogleService-Info.plist` in `ios/Runner/`.
   - Ensure `lib/firebase_options.dart` and platform API keys (e.g., Google Maps) are properly configured.

4. **Generate platform launcher icons** *(optional, required only when updating `assets/icon/app_icon.png`)*
   ```bash
   dart run flutter_launcher_icons
   ```

5. **Run the application**
   ```bash
   # Launch on a connected mobile device or emulator
   flutter run

   # Launch on web
   flutter run -d chrome
   ```

---

## Quality Assurance & Testing

Execute static code analysis and automated test suites prior to submitting changes:

```bash
# Run Dart static analyzer
flutter analyze

# Execute unit and widget tests
flutter test
```

---

## Build & Deployment

Generate production-ready release artifacts for each target platform:

```bash
# Android (Google Play App Bundle & APK)
flutter build appbundle --release
flutter build apk --release

# iOS (App Store Archive)
flutter build ios --release

# Web (Production deployment for aflaosi.com)
flutter build web --release
```

---

## Support & Contact

For technical inquiries, merchant onboarding, or platform support:

- **Platform:** [https://aflaosi.com](https://aflaosi.com)
- **Support Email:** [support@aflaosi.com](mailto:support@aflaosi.com)
- **Organization:** Gilbert Grunitzky — *All rights reserved.*
````

