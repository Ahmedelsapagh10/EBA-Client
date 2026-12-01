# Shared code for EBA Client

- `api/` and `error/` provide the HTTP client and error mapping used by the account repositories.
- `initialization/` starts localization, storage, and notifications. `notification_services/` handles Firebase messages and local alerts.
- `preferences/` stores onboarding completion, language, appearance, and account session values.
- `utils/app_colors.dart`, `utils/app_strings.dart`, and `utils/assets_manager.dart` define the EBA palette, app name, and shared brand assets.
- `services/` and `widgets/` provide device actions and UI components shared by EBA screens.

Inspection project models, sample data, and views live under `lib/features/main_screen/`. Arabic and English copy lives under `assets/lang/`.
