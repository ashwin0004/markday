# MarkDay

<p align="center">
  <img src="web/icons/Icon-512.png" alt="MarkDay app icon" width="144" />
</p>

<h1 align="center">MarkDay</h1>
<p align="center"><strong>Make every milestone count.</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-4CAF50" alt="Platforms" />
  <img src="https://img.shields.io/badge/Version-1.0.0-blue" alt="Version 1.0.0" />
</p>

MarkDay is an offline-first countdown and lock-screen wallpaper studio built with Flutter. Create countdowns for the moments that matter, personalize their visual style, and turn important dates into beautiful wallpaper designs.

## Preview

The repository currently includes the MarkDay app icon. Add real screenshots of the app to `screenshots/` and embed them here when available. Screenshots are more useful than mockups because they show the actual interface and features.

<!-- Suggested screenshot layout once screenshots are added:
<p align="center">
  <img src="screenshots/home.png" alt="MarkDay home screen" width="24%" />
  <img src="screenshots/editor.png" alt="Countdown editor" width="24%" />
  <img src="screenshots/wallpaper-studio.png" alt="Wallpaper studio" width="24%" />
  <img src="screenshots/settings.png" alt="Settings screen" width="24%" />
</p>
-->

## Features

- **Milestone countdowns** — create and manage events with target dates and countdown information.
- **Wallpaper studio** — customize countdown-inspired wallpapers with visual styles and design presets.
- **Themes and vibe packs** — explore curated visual themes and reusable starter templates.
- **Lock-screen safe zones** — preview wallpaper layouts with safe areas in mind, helping keep important content clear of system UI.
- **Notifications and background support** — schedule event reminders and support background updates.
- **Calendar export** — generate calendar event data in the ICS format.
- **Backup and restore** — export and import app data to keep your milestones portable.
- **Offline-first storage** — keep your personal countdown data on-device without requiring an account or cloud backend.
- **Share and export** — share generated content and backups using the device's available sharing options.
- **Light and dark appearance** — choose the app chrome that suits your preference.

## Tech Stack

| Technology | Purpose |
| --- | --- |
| Flutter / Dart | Cross-platform app development |
| Riverpod | State management |
| Shared Preferences | Local preferences and persistence |
| Path Provider | App file and storage paths |
| Flutter Local Notifications | Reminder notifications |
| Workmanager | Background task support |
| Google Fonts | Typography |
| Image Picker | Select images for customization |
| Archive | Backup archive handling |
| Share Plus / File Picker | Sharing and file import/export |
| Timezone / Intl | Date, time and localization utilities |

## Project Structure

```
lib/
├── app.dart
├── main.dart
├── core/
│   ├── constants/       # Presets, icons and vibe packs
│   ├── theme/           # App themes
│   └── utils/           # Countdown, calendar and contrast utilities
├── data/                # Local data repositories and starter templates
├── domain/              # Event models and repository contracts
├── presentation/
│   ├── providers/       # Riverpod providers
│   ├── screens/         # Home, editor, studio, resources and settings
│   └── widgets/         # Reusable UI components
├── renderer/            # Wallpaper and particle rendering
└── services/            # Notifications, backups, calendar and exports

test/                    # Unit and widget tests
web/                     # Flutter web entry point and app icons
.github/workflows/       # Continuous integration
```

## Getting Started

### Prerequisites

- Flutter 3.50.4 (the version used by CI; Dart 3.14 or later)
- Android Studio or another editor configured for Flutter
- A device or emulator

### Run locally

1. Clone the repository:

   ```bash
   git clone https://github.com/ashwin0004/markday.git
   cd markday
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Check available devices:

   ```bash
   flutter devices
   ```

4. Run the app:

   ```bash
   flutter run
   ```

### Run tests

Run the project's automated tests:

```bash
flutter test
```

### Analyze the code

```bash
flutter analyze
```

### Build an Android APK

```bash
flutter build apk --release
```

The generated APK is typically located at `build/app/outputs/flutter-apk/app-release.apk`.

### Build for the web

```bash
flutter config --enable-web
flutter build web --release
```

The generated web app is placed in `build/web`. This directory can be deployed to a static hosting provider such as Netlify. Some mobile-specific capabilities, especially background work and notifications, may behave differently or be unavailable in a browser.

## Continuous Integration

A GitHub Actions workflow runs Flutter dependency installation, static analysis, tests, and a production web build whenever changes are pushed to `main` or a pull request targets `main`. Check the **Actions** tab to see the result.

## Platform Notes

The repository contains Flutter platform project folders for Android, iOS, web, Windows, macOS and Linux. Actual build and runtime support can vary by platform, especially for notifications and background tasks. Android is the recommended starting point; validate platform-specific behavior on each target before distributing a release.

## Roadmap

- Add real app screenshots and a short demo video.
- Publish installable Android release builds.
- Expand accessibility and localization support.
- Validate platform-specific behavior across supported devices.

## Contributing

Contributions, bug reports and suggestions are welcome. For larger changes, open an issue first to discuss the proposal.

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature/your-feature`.
3. Commit your changes: `git commit -m "Add your feature"`.
4. Push the branch and open a pull request.

## License

No license file is currently included. Unless a license is added, the repository's default copyright applies and reuse or redistribution is not automatically permitted.

---

<p align="center">Built with Flutter 💙</p>
