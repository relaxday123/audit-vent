Build and lint the Flutter mobile app. Run these steps in order:

1. `cd mobile && flutter pub get`
2. `cd mobile && dart run build_runner build --delete-conflicting-outputs`
3. `cd mobile && flutter analyze`

Report any lint errors or warnings. If clean, confirm success.
