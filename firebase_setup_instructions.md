# Firebase Setup Instructions for Protest Coordination App

## 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Create a project"
3. Enter project name: "protest-coordination-nepal"
4. **Disable Google Analytics** (for privacy and efficiency)
5. Click "Create project"

## 2. Add Android App

1. In your Firebase project, click "Add app" → Android
2. Enter package name: `com.example.noticeboard_app`
3. Enter app nickname: "Protest Coordination Nepal"
4. Click "Register app"
5. Download `google-services.json`
6. Place the file in `android/app/google-services.json`

## 3. Enable Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location close to your users
5. Click "Done"

## 4. Set up Authentication (Skip for Now)

1. **Skip Authentication for now** - Anonymous posting is safer for protest coordination
2. This reduces complexity and potential security risks
3. Can be added later if needed

## 5. Configure Security Rules

In Firestore Database → Rules, replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read/write access to all posts (for anonymous posting)
    match /posts/{document} {
      allow read, write: if true; // Anonymous access for protest coordination
    }
  }
}
```

## 6. Test Connection

Run the app and check if posts can be fetched from Firestore.

## 7. Production Setup

For production:
1. Change Firestore rules to be more restrictive
2. Set up proper user authentication
3. Add data validation
4. Configure push notifications