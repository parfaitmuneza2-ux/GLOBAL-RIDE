# GLOBAL RIDE — merged Flutter Android project

This package combines the first uploaded Dart file as the main application with the Android-ready Flutter project setup, build workflow, and setup guidance from the uploaded ZIP.

## What was merged

- `lib/main.dart` is based on your **first uploaded Dart file**.
- The second uploaded Dart file was byte-for-byte identical to the first, so it did not contain additional code to merge.
- The third ZIP contributed the Flutter project setup, project documentation, and GitHub Actions Android APK build workflow.
- `pubspec.yaml` now declares the packages imported by the main Dart file: Firebase Core/Auth, Google Maps, Geolocator, HTTP, and URL Launcher.

## Build an APK with GitHub Actions

1. Create a GitHub repository, for example `global-ride`.
2. Upload the **contents** of this folder to the repository root (so `pubspec.yaml`, `lib/`, and `.github/` are at the root).
3. In GitHub, open **Actions** and enable workflows if prompted.
4. Select **Build GLOBAL RIDE Android APK** and choose **Run workflow**. A push to the `main` branch also starts a build.
5. When the workflow finishes, open the run and download the `global-ride-release-apk` artifact.
6. Extract the artifact ZIP; it contains `app-release.apk`.

The workflow creates the Android platform folder, installs dependencies, and runs `flutter build apk --release`.

## Required setup before live features work

The APK can be compiled without configuring your own Firebase project, but live Firebase phone verification needs Firebase setup:

1. Create a Firebase project.
2. Add an Android app with package ID `com.globalride.global_ride` (or update the package ID consistently).
3. Follow the FlutterFire instructions and run `flutterfire configure` in a local Flutter environment, or add the generated Android Firebase configuration using the official Firebase instructions.
4. Enable Phone sign-in in Firebase Authentication and configure test phone numbers while developing.

Google Maps also needs an Android Maps SDK API key and billing/API access enabled in Google Cloud. Add the key to the Android manifest under the `<application>` element:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY" />
```

Add location permissions to `android/app/src/main/AndroidManifest.xml` above `<application>` if they are not already present:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

Do not commit private credentials or signing keys to a public repository.

## Important prototype limitations

This is an Android-buildable Flutter project, not yet a fully operational transport marketplace. Phone OTP, map access, location, payment checkout, ride dispatch, hotel inventory, translation, and SOS services need their respective provider accounts, backend endpoints, permissions, and real-device testing. The checkout screen expects a backend endpoint; do not enter real payment details until a trusted payment provider and secure backend are configured. Demo booking records are not confirmed rides.

## Local build (optional)

With Flutter and Android Studio installed:

```bash
flutter create . --platforms=android --project-name global_ride --org com.globalride
flutter pub get
flutter build apk --release
```

APK output:
`build/app/outputs/flutter-apk/app-release.apk`
