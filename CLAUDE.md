# Claude Code Project Context

Read and strictly enforce `@docs/AGENT_RULES.md`, `@docs/ARCHITECTURE.md`, and the API documentation file in the project root across all tasks.

## Build & Verification Commands
- Install packages: `flutter pub get`
- Static analysis: `flutter analyze`
- Run tests: `flutter test`
- Run app: `flutter run`

## Architectural Guardrails
- **API Contract:** Always inspect the root API documentation file before writing or modifying `lib/core/models/` or `repository/` classes.
- **Architecture:** Feature-First (`lib/features/<feature>/{binding,controller,repository,view,widgets}`) + shared `lib/core/`.
- **State/DI/Routes:** GetX (`GetxController`, `Bindings`, `GetView`, named routes in `app_routes.dart`). Never pass `BuildContext` into controllers.
- **Auth & Backend:** `supabase_flutter` (Email/Password, Google, Facebook) via dedicated Repository classes only.
- **Theming:** Primary `#8E6CEF`. Ensure full compatibility with both Light and Dark themes (`AppTheme`).
- **Dependencies:** Keep `pubspec.yaml` lightweight. No `build_runner` or code-gen packages.
- Always run `flutter analyze` after editing Dart files to verify zero lint or type errors.