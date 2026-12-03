# DOINK Scanner v1.0.0

A Flutter Android app for AI-assisted vehicle and architecture identification. DOINK is an independently developed project with original branding and interface.

## Included
- Camera capture and gallery image selection
- AI-assisted vehicle and building identification using Google Gemini Vision
- Vehicle profiles and approximate architectural profiles, with unsupported details left unknown
- Local scan history and a saved collection for vehicles and structures
- Persistent image copies and local records
- Gemini API key/model configuration in Settings
- Original DOINK interface, supplied app logo, scanner reticle and scan-card-style results
- Android launcher icon generation

## Requirements
- Flutter stable (Dart SDK >=3.6)
- Android SDK and Java
- Gemini API key from Google AI Studio

## Run
```bash
flutter pub get
dart run flutter_launcher_icons
flutter run
```

## Build release APK
```bash
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

## Gemini API key
1. Open https://aistudio.google.com/apikey and sign in.
2. Select **Create API key**.
3. Select or create a Google Cloud project when prompted.
4. Copy the key and enter it under **Setup → Gemini API** in the app.
5. Check model availability and quotas in AI Studio. Free-tier access and limits depend on account, project and model eligibility.

Choose **DOINK IT** to take a photo or select an existing image. The app automatically classifies the subject as a vehicle or structure; supported scans are saved in the scan log, and bookmarked results appear in **Collection**.

## Important limitations
- This is an AI visual identification tool, not a VIN decoder or a verified vehicle-specification database.
- Images cannot reliably establish exact engine code, trim, powertrain, transmission, drivetrain, building provenance, construction date or hidden structure. Unknown values are intentionally left unknown, and architectural periods and dimensions are estimates.
- The app does not identify vehicle locks, alarms, trackers, or other security status.
- AI results can be wrong. Verify important details using the VIN, manufacturer records or a trusted vehicle data provider.
- The API key is stored in local app preferences. This is suitable for personal testing, not a public commercial release. A production release should use a secured backend.
- The app uses its own branding and interface. The supplied logo remains a temporary project asset and will be replaced separately.
