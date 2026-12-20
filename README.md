<div align="center">
  <img src="assets/images/eba_wordmark.png" alt="CPV ARABIA · EBA" width="224" />
  <h1>EBA Client</h1>
  <p>CPV Arabia’s client app for existing building inspections.</p>
</div>

## What’s in the app

- Arabic and English onboarding and Saudi mobile-number sign-in with a four-digit verification code.
- Search and filter projects, check inspection progress and open versioned reports.
- Review observations in a tree, list or matrix, find them in an interactive room view or floor plan and share a printable HTML report.
- Configure a package, enter property and billing details and review a quote. SADAD references represent an amount due.
- Arabic and English interfaces with light and dark themes.

## Run locally

Use Flutter 3.41.9 with Dart 3.11.5.

```sh
flutter pub get
flutter run
```

The default entry point uses no internal accounts. Mobile authentication, projects, report archives, requests and payments require backend contracts. Unconfigured services return an unavailable state. The existing email recovery routes require an HTTPS base URL ending in a slash via `--dart-define=EBA_API_BASE_URL=...`.

### Internal preview

Run `flutter run --debug -t dev/main.dart`. Enter any nonempty numeric mobile number and any four digits for the verification code. Arabic numerals work too. Every number opens the same fictitious account. Its saved contact details come from [dev/client.json](dev/client.json). New orders stay in memory until restart. The preview does not send an SMS, charge a card, issue a real SADAD bill or fetch client data from a server.

- Open Al Yasmin Villa and search for `N-020` to follow one finding across the list, floor plan, tour and selected report.
- Edit `dev/client.json`, run `dart dev/generate_fixture.dart` and restart the internal target to refresh the embedded copy. Only development code imports this file.
- Pass `--dart-define=EBA_STRICT_LOGIN=true` to exercise login errors with the original local credentials in `dev/login.dart` and the phone in the JSON.
- Pass `--dart-define=EBA_PAYMENT_SCENARIO=failed`, `cancelled` or `pending` to exercise payment outcomes.

Use `flutter devices` to list available targets and `flutter run -d <device-id>` to select one. For iOS, install the project’s CocoaPods dependencies with `cd ios && pod install` if needed.

## EBA identity

The reference defines the Optima **CPV ARABIA** wordmark and the **E · B · A** lockup. The light palette uses navy `#152949`, blue `#31538E`, deep blue `#15386E`, teal `#0DA193`, and a light background `#F5F6F9`.

- `assets/images/eba_wordmark.png` is the in-app wordmark.
- `assets/images/app_icon.png` is the source for Android, iOS, web, Windows, and macOS launcher icons. After replacing it, run `dart run flutter_launcher_icons -f flutter_launcher_icons.yaml`.
- `lib/core/utils/app_colors.dart` and `lib/config/themes/app_colors_extension.dart` define the shared palette.
- `assets/lang/ar.json` and `assets/lang/en.json` contain localized interface copy.
- `dev/inspection_data.dart` maps the local JSON to the existing project, report and catalog models.
- The Saudi flag in the sign-in form uses Twemoji graphics by Twitter, Inc. and contributors, cropped to remove transparent padding. [Source](https://github.com/twitter/twemoji/blob/v14.0.2/assets/72x72/1f1f8-1f1e6.png) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## Verification

```sh
flutter analyze
flutter test
```

On a fresh install, confirm that the splash opens onboarding. Complete onboarding, relaunch, and confirm that the splash opens sign-in. In the internal build, filter projects, open a project, and check the layout in Arabic, English, and dark mode. Check the launcher icon and label on Android and iOS.
