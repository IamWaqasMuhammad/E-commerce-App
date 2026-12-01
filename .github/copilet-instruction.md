# GitHub Copilot Instructions

Follow the project standards defined in `docs/AGENT_RULES.md`, `docs/ARCHITECTURE.md`, and the root API documentation file.

- **Stack:** Flutter, Dart (null-safe), GetX (`get`), and Supabase (`supabase_flutter`).
- **Forbidden:** Firebase packages, Riverpod/Bloc/Provider, and code-generation libraries (`build_runner`, `freezed`, `json_serializable`).
- **API & Models:** Match exact endpoints and JSON keys from the API documentation file in the project root. Write manual `fromJson` and `toJson` methods.
- **Authentication:** Support Email/Password, Google Sign-In, and Facebook Login via `AuthRepository` with proper `AuthException` handling.
- **GetX Rules:**
  - Extend `GetView<FeatureController>` for screens and `GetxController` for controllers.
  - Register dependencies lazily in `*Binding extends Bindings` using `Get.lazyPut`.
  - Wrap only leaf widgets needing reactivity in `Obx(() => ...)`—never wrap an entire `Scaffold`.
  - Dispose all `TextEditingController` and `FocusNode` instances in `onClose()`.
- **Theming (`#8E6CEF`):** Use `AppColors` and `Theme.of(context)` so all UI components render cleanly in both Light and Dark mode.