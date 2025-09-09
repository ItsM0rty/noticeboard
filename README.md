# Protest Coordination App

A hyper-efficient, bare-bones mobile app for coordinating protests and emergency responses in Nepal. Built for maximum efficiency and minimal data usage during critical situations.

## Features

- **Emergency Coordination**: Real-time updates for protest coordination
- **Categories**: Emergency, Location, Medical, Legal Aid, Resources, Updates
- **Dark Mode**: Battery-saving dark theme for extended use
- **Offline Capability**: Works without internet connection
- **Hyper-Efficient**: Minimal data usage and fast loading
- **Location-Based**: Quick location sharing for coordination
- **Emergency Contacts**: Built-in contact information sharing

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

## Efficiency Optimization

- **Firestore Reads**: Limited to 30 posts for faster loading
- **Minimal Data**: Text-only posts, no heavy media
- **Offline-First**: Aggressive local caching for unreliable connectivity
- **Dark Mode**: Reduces battery usage during extended use
- **Quick Access**: Streamlined UI for emergency situations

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