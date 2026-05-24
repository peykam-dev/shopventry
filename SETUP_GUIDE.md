# Shopventry - Setup & Deployment Guide

## Prerequisites

- **Flutter**: Version 3.10.7 or higher
- **Dart**: Included with Flutter
- **Android Studio** (for Android development) or **Xcode** (for iOS development)
- **Google Cloud Console** account (for Google Sign-in)
- **Firebase** account

## Step 1: Firebase Setup

### 1.1 Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project called "shopventry"
3. Enable Analytics (optional)

### 1.2 Register Android App
1. In Firebase Console → Project Settings
2. Click "Add app" → Android
3. Package name: `dev.quomira.shopventry`
4. App nickname: Shopventry
5. Download `google-services.json`
6. Place it in `android/app/`

### 1.3 Register iOS App
1. Click "Add app" → iOS
2. Bundle ID: `dev.quomira.shopventry`
3. App nickname: Shopventry
4. Download `GoogleService-Info.plist`
5. Open iOS project and add the plist file to Xcode
6. Add it to all targets

### 1.4 Enable Authentication
1. Navigate to **Authentication** in Firebase Console
2. Enable **Google** as a sign-in provider
3. Configure OAuth consent screen with your app details

### 1.5 Create Firestore Database
1. Navigate to **Firestore Database**
2. Click "Create Database"
3. Choose **Production mode** for security rules
4. Choose your region (closest to users)

### 1.6 Create Firestore Rules
Navigate to **Firestore** → **Rules** and add:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to only access their own data
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    match /products/{document=**} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
    
    match /sales/{document=**} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
  }
}
```

### 1.7 Create Storage Rules
Navigate to **Storage** → **Rules** and add:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

## Step 2: Google Sign-in Configuration

### 2.1 Get OAuth Credentials
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your Firebase project
3. Navigate to **Credentials**
4. Click **Create Credentials** → **OAuth 2.0 Client ID**
5. Select **Android** or **iOS** as application type

### 2.2 Android Configuration
1. Get SHA-1 fingerprint:
   ```bash
   cd android
   ./gradlew signingReport
   ```
2. Add SHA-1 fingerprint to Google Cloud Console
3. Download OAuth 2.0 Client ID

### 2.3 iOS Configuration
1. In Xcode, get the Bundle ID: `dev.quomira.shopventry`
2. Add Bundle ID to Google Cloud Console
3. Download Client ID

## Step 3: Project Setup

### 3.1 Clone and Install
```bash
# Clone the repository
git clone <repo_url>
cd shopventry

# Get dependencies
flutter pub get
```

### 3.2 Configure Firebase Options
The `firebase_options.dart` file is already pre-configured. Update it with your Firebase credentials from the Firebase Console.

### 3.3 Android Configuration
1. Open `android/app/build.gradle`
2. Ensure `minSdkVersion` is 21 or higher
3. Ensure `targetSdkVersion` is 34 or higher

### 3.4 iOS Configuration
1. Open `ios/Podfile`
2. Set `platform :ios, '12.0'` or higher
3. Run `flutter pub get` to generate podfile changes

## Step 4: Build for Android

### 4.1 Create Release Keystore
```bash
keytool -genkey -v -keystore ~/shopventry.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias shopventry
```

### 4.2 Configure Signing
Create `android/key.properties`:
```properties
storePassword=<password_from_above>
keyPassword=<password_from_above>
keyAlias=shopventry
storeFile=<path_to>.jks
```

Add to `android/app/build.gradle`:
```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile file(keystoreProperties['storeFile'])
        storePassword keystoreProperties['storePassword']
    }
}

buildTypes {
    release {
        signingConfig signingConfigs.release
    }
}
```

### 4.3 Build APK
```bash
flutter build apk --release
```

Output: `build/app/outputs/apk/release/app-release.apk`

### 4.4 Build App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Step 5: Build for iOS

### 5.1 Install Pods
```bash
cd ios
pod install --repo-update
cd ..
```

### 5.2 Build IPA
```bash
flutter build ipa --release
```

### 5.3 For TestFlight/App Store
Use Xcode to submit the build or use Transporter app:
```bash
flutter build ipa --release
open build/ios/ipa/*.ipa
```

## Step 6: Testing

### 6.1 Run on Emulator/Simulator
```bash
# Android Emulator
flutter run

# iOS Simulator
flutter run -d "iPhone Simulator"
```

### 6.2 Test Different Locales
```bash
# Russian
flutter run --dart-define=LOCALE=ru

# Turkish
flutter run --dart-define=LOCALE=tr
```

### 6.3 Test Dark Mode
Use the app's settings to toggle dark mode or:
```bash
flutter run --dark-mode
```

## Step 7: Deployment

### 7.1 Google Play Store
1. Create Google Play Developer account
2. Create app listing
3. Upload App Bundle from Step 4.4
4. Fill in app details, screenshots, description
5. Set content rating
6. Review and publish

### 7.2 Apple App Store
1. Create Apple Developer account
2. Create app in App Store Connect
3. Upload IPA using Transporter
4. Fill in app details, screenshots, description
5. Set content rating
6. Submit for review

## Environment Variables

Create `.env` file in project root (optional for different configurations):
```
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_API_KEY=your_api_key
GOOGLE_OAUTH_CLIENT_ID=your_client_id
```

## Troubleshooting

### Common Issues

**Issue**: Google Sign-in fails on Android
- Solution: Verify SHA-1 fingerprint is added to Firebase Console
- Check: `flutter run` then check Logcat for errors

**Issue**: Firestore rules errors
- Solution: Ensure you're logged in with correct user
- Check: Firebase Console → Firestore → Rules → Test

**Issue**: iOS Pod issues
- Solution: `cd ios && rm -rf Pods && pod install --repo-update && cd ..`

**Issue**: Flutter version mismatch
- Solution: `flutter upgrade` or `flutter downgrade`

**Issue**: Assets not loading
- Solution: Run `flutter clean` and `flutter pub get`

## Database Backup

### Backup Firestore
1. Go to Firebase Console → Firestore
2. Click "⋮" (menu) → Export
3. Select collections to export
4. Choose Google Cloud Storage location

### Restore Firestore
1. Go to Firebase Console → Firestore
2. Click "⋮" (menu) → Import
3. Select backup file from Cloud Storage

## Monitoring

### Enable Firebase Monitoring
1. Firebase Console → Performance
2. Firebase Console → Crashlytics
3. Firebase Analytics dashboard for user insights

### View Logs
```bash
flutter logs

# Filter by tag
flutter logs --grep "YOUR_TAG"
```

## Security Best Practices

✅ **Implemented**
- Firebase Security Rules
- Authentication required
- Local user data only
- No sensitive data in code

🔐 **Additional Recommendations**
- Use App Signing by Google Play
- Enable two-factor authentication for Firebase Console
- Review Firebase Security Audit regularly
- Implement rate limiting for API calls
- Use ProGuard/R8 for code obfuscation (enabled by default)

## Performance Optimization

- **Firestore Queries**: Already optimized with proper indexing
- **Image Caching**: Uses `cached_network_image`
- **State Management**: Provider pattern for efficient updates
- **Lazy Loading**: Lists implement lazy loading

## Version Management

Current version: **1.0.0**

To update version:
1. Edit `pubspec.yaml` → `version: 1.0.1+2`
2. Format: `version: major.minor.patch+build`
3. Rebuild and re-upload

## Support & Documentation

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Docs](https://firebase.google.com/docs)
- [Easy Localization](https://pub.dev/packages/easy_localization)
- [Provider Documentation](https://pub.dev/packages/provider)

## Contact

For technical support and inquiries, please create an issue in the repository.

---

Happy coding! 🚀
