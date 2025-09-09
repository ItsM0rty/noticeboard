# Noticeboard App

A lightweight, text-first noticeboard app for sharing verified information with group chat capabilities.

## Features

- **Noticeboard**: Central hub for verified posts from admins, NGOs, and unions
- **Categories**: Alerts, Medical, Legal, Logistics, and General
- **Dark Mode**: Battery-saving dark theme by default
- **Offline Caching**: View posts even without internet connection
- **Lightweight**: Optimized for low data usage and fast performance

## Tech Stack

- **Frontend**: Flutter (Android first, iOS later)
- **Backend**: Firebase (Firestore + Auth + FCM)
- **State Management**: Provider
- **Storage**: Firebase Storage (with size limits)

## Quick Start

### Prerequisites

1. **Flutter SDK** (3.0.0 or later)
2. **Android Studio** with Android SDK
3. **Firebase Project** (for backend)

### Installation

1. **Install Flutter**:
   ```bash
   # Using VS Code (Recommended)
   # 1. Install VS Code
   # 2. Install Flutter extension
   # 3. Press Ctrl+Shift+P → "Flutter: New Project"
   # 4. Click "Download SDK" when prompted
   
   # Or manual installation
   # Download from https://flutter.dev/docs/get-started/install/windows
   # Extract to C:\dev\flutter
   # Add C:\dev\flutter\bin to PATH
   ```

2. **Install Android Studio**:
   - Download from https://developer.android.com/studio
   - Install with Android SDK Platform (API 35)
   - Accept all licenses: `flutter doctor --android-licenses`

3. **Set up Firebase**:
   - Go to https://console.firebase.google.com
   - Create a new project
   - Add Android app with package name: `com.example.noticeboard_app`
   - Download `google-services.json` to `android/app/`

4. **Run the app**:
   ```bash
   flutter pub get
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── post.dart            # Post data model
├── services/
│   └── firestore_service.dart # Firebase operations
├── screens/
│   ├── home_screen.dart     # Main noticeboard view
│   └── add_post_screen.dart # Create new posts
└── widgets/
    ├── post_card.dart       # Post display widget
    └── category_filter.dart # Category filtering
```

## Cost Optimization

- **Firestore Reads**: Limited to 50 posts, batched operations
- **File Uploads**: Restricted to 200KB max
- **Caching**: Aggressive local caching for offline use
- **Dark Mode**: Reduces battery usage

## Development

### Adding New Features

1. **New Post Categories**: Update `FirestoreService.categories`
2. **UI Changes**: Modify widgets in `lib/widgets/`
3. **Data Models**: Add to `lib/models/`

### Testing

```bash
flutter test
flutter run --debug
```

## Deployment

### Android APK

```bash
flutter build apk --release
```

### Play Store

1. Create signed APK
2. Upload to Google Play Console
3. Follow Play Store guidelines

## License

This project is licensed under the MIT License.