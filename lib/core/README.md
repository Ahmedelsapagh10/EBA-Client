# Shared code for EBA Client

- `api/` and `error/` provide the HTTP client and error mapping used by the account repositories.
- `initialization/` starts localization, storage, and notifications. `notification_services/` handles Firebase messages and local alerts.
- `preferences/` stores onboarding completion, language, appearance, and account session values.
- `utils/app_colors.dart`, `utils/app_strings.dart`, and `utils/assets_manager.dart` define the EBA palette, app name, and shared brand assets.
- `widgets/` contains UI components shared by EBA screens.

Project summaries live under `lib/features/main_screen/`, notifications under `lib/features/notifications/`, inspection details under `lib/features/project/`, and orders under `lib/features/inspection_request/`. The default entry point uses the real repositories awaiting confirmed backend endpoints in `lib/core/api/end_points.dart`. Test-only fixtures live strictly under `test/support/`. Arabic and English copy lives under `assets/lang/`.
