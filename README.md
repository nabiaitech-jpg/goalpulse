# GoalPulse - Personal Task Tracker

A modern, highly responsive Flutter-based personal task and goal tracking application. Designed with premium aesthetics, responsive interface sizing, and a focus on keeping you on top of your daily goals through timely notifications, rich analytics, and an intuitive UI.

## 📱 Application Functionality

- **Task Management**: Create, view, update, and delete daily tasks and personal goals seamlessly.
- **Local Notifications & Alarms**: Reliable scheduled task alerts triggering customized alarm buzzers 10 minutes before your deadlines.
- **Dashboard & Analytics**: Track weekly trends with visual charts, and receive comprehensive end-of-day summary popups.
- **Date Range Filters**: Filter and review tasks based on specific customized date ranges.
- **Offline Persistence**: Secure and deeply integrated on-device data persistence via `sqflite` (SQLite database).
- **Responsive Animations**: Beautiful transitions and elements crafted with `lottie` animations and `google_fonts`.
- **Cross-Platform Architecture**: Highly scalable project built for Android/iOS native compilation.

## 🛠️ Technology Stack

- **Framework**: [Flutter](https://flutter.dev) (^3.38.4)
- **Language**: [Dart](https://dart.dev) (^3.9.0)
- **Responsive Layout**: `sizer` (^2.0.15) ensures device-agnostic dimensions across differing screen formats.
- **Local Database**: `sqflite` (^2.3.3) combined with `path` (^1.9.0) for robust local SQL storage.
- **Preferences**: `shared_preferences` (^2.2.2) for quick caching of localized settings.
- **Notifications Engine**: `flutter_local_notifications` (^17.2.3) combined with `timezone` (^0.9.4) for complex scheduling tasks.
- **Visuals & Charts**: `fl_chart` (^0.65.0) for interactive data representations and dashboards, along with `lottie` (^3.3.2) for stunning fluid animations.
- **Typography & Icons**: Dynamic `google_fonts` (^6.1.0) and SVG rendering via `flutter_svg` (^2.0.9). Accesses remote images using `cached_network_image`.

## 🚀 Setup & Run Instructions

### Prerequisites
- Install the **Flutter SDK** (^3.38.4 or above) and **Dart SDK**.
- Install an IDE: **Android Studio** or **VS Code** (with the official Flutter & Dart extensions installed).
- Configure an **Android SDK** (for Android builds) or **Xcode** (for iOS builds/simulators).

### Running Locally

1. **Open the repository** inside your terminal at the root `goalpulse` folder.
2. **Fetch and install all package dependencies:**
   ```bash
   flutter pub get
   ```
3. **Launch the application** on a running emulator or connected physical device:
   ```bash
   flutter run
   ```

## 📦 Building the Application (APK for Android)

To generate an installable Android package (.apk) for real-world testing or release distribution:

1. Clean the current build data and fetch fresh packages to avoid caching errors:
   ```bash
   flutter clean
   flutter pub get
   ```
2. Build the Android Release APK:
   ```bash
   flutter build apk --release
   ```
3. **Deploy the APK:**
   Once successfully built, you will find your compiled APK located exactly at:
   `build/app/outputs/flutter-apk/app-release.apk`
   
   *You can copy this `.apk` directly to your Android device to install and use the app.*

## 💬 Best Prompts Used During Development

Throughout the development lifecycle, we utilized iterative, high-context AI prompts to construct and refine the application perfectly:

1. **"Enhancing Goal Tracker Prototype"** - Used for evolving initial basic concepts into an immersive, premium-tier experience complete with granular date range filters.
2. **"Running Personal Task Tracker" / "Previewing Web Prototype"** - Used to configure rapid high-fidelity UI previews in browser prototypes before transitioning to the Flutter SDK.
3. **"Fixing Goal Pulse App Issues"** - A multi-layered prompt used to batch-resolve intricate functional bugs including navigation loops, redirection handlers, and state-refresh bugs.
4. **"Fixing GoalPulse Notification Issues"** - Crucial prompt used to correctly engineer exact background alarms triggering Android-specific schedules inside `flutter_local_notifications`, eliminating delayed constraints and redundant popup loops.
5. **"Running Goal Pulse Application" & "Building Goal Pulse APK"** - Used actively for orchestrating gradle build scripts, managing SDK environment requirements, and successfully compiling the release-ready mobile application artifact.

## 📁 Project Structure

```text
goalpulse/
├── android/            # Android-specific configuration & build setup
├── build/              # Compiled output directory containing Android APK artifacts
├── ios/                # iOS platform configuration
├── lib/
│   ├── core/           # Core configurations and constant variables
│   ├── data/           # sqflite Database helpers and state models
│   ├── presentation/   # UI screens/widgets (Dashboard, Task Mgmt, Splash)
│   ├── routes/         # Centralized application routing structure
│   ├── services/       # Core background integrations (NotificationService)
│   ├── theme/          # App-wide color, styling, and typography theming logic
│   ├── widgets/        # Reusable, customized UI components 
│   └── main.dart       # Primary application entry point & root execution
├── assets/             # Bundled static application assets (images, launcher_icon)
├── pubspec.yaml        # Complete dart dependencies, plugin registry, & font configuration
└── README.md           # Project documentation manual
```

## 🎨 Asset Configuration Guidelines

- **Typography**: The app bypasses locally downloaded fonts to preserve minimal bundle sizing, using `google_fonts` mapped securely at runtime.
- **Assets Directory**: All static icons, splash assets, and launcher images belong strictly inside the `assets/` and `assets/images/` pipelines, as registered safely in `pubspec.yaml`.

---
*Developed with ❤️ on goalpulse.*
