<div align="center">
  <img src="assets/images/eba_wordmark.png" alt="CPV ARABIA · EBA" width="224" />
  <h1>EBA Client</h1>
  <p>CPV Arabia’s client app for existing building inspections.</p>
</div>

## What’s in the app

- Arabic and English onboarding, sign-in, and password recovery screens.
- Four sample inspection projects from the EBA mobile reference. Browse by status and open a project to see its property type, inspection package, visit date, observation count, and available report versions.
- Arabic right-to-left layouts, English left-to-right layouts, and a light/dark appearance toggle.

Project previews use bundled sample data and images from the reference. Sign-in and password recovery currently simulate responses. Report versions in the previews are sample metadata. Live inspection data, report downloads, tours, plans, and inspection requests require additional implementation.

## Run locally

Use Flutter 3.41.9 with Dart 3.11.5.

```sh
flutter pub get
flutter run
```

Use `flutter devices` to list available targets and `flutter run -d <device-id>` to select one. For iOS, install the project’s CocoaPods dependencies with `cd ios && pod install` if needed.

## EBA identity

The reference defines the Optima **CPV ARABIA** wordmark and the **E · B · A** lockup. The light palette uses navy `#152949`, blue `#31538E`, deep blue `#15386E`, teal `#0DA193`, and a light background `#F5F6F9`.

- `assets/images/eba_wordmark.png` is the in-app wordmark.
- `assets/images/app_icon.png` is the source for Android, iOS, web, Windows, and macOS launcher icons. After replacing it, run `dart run flutter_launcher_icons -f flutter_launcher_icons.yaml`.
- `lib/core/utils/app_colors.dart` and `lib/config/themes/app_colors_extension.dart` define the shared palette.
- `assets/lang/ar.json` and `assets/lang/en.json` contain localized copy and sample project names.
- `lib/features/main_screen/data/main_repo.dart` defines the bundled sample project metadata.

## Verification

```sh
flutter analyze
flutter test
```

On a fresh install, confirm that the splash opens onboarding. Complete onboarding, relaunch, and confirm that the splash opens sign-in. After demo sign-in, filter the sample projects, open a project, and check the layout in Arabic, English, and dark mode. Check the launcher icon and label on Android and iOS.
