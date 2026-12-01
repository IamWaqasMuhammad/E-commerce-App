---
description: Scaffold a new Feature-First module following GetX, Supabase, and Light/Dark theme rules
---

# Scaffold New Feature Workflow

When the user asks to create or scaffold a new feature `<feature_name>`:

1. **Inspect API Docs:** Read the API documentation file in the project root to verify endpoints, request parameters, and JSON keys for `<feature_name>`.
2. **Check Existing Models:** Check `lib/core/models/`. Create or update the required model with manual `fromJson` and `toJson` methods (no `build_runner`).
3. **Create Folder Structure:** Create the following folders under `lib/features/<feature_name>/`:
   - `binding/`
   - `controller/`
   - `repository/`
   - `view/`
   - `widgets/`
4. **Implement Repository:** Create `<feature_name>_repository.dart` handling all Supabase / REST API calls with `try-catch` blocks for `AuthException` and `PostgrestException`.
5. **Implement Controller:** Create `<feature_name>_controller.dart` extending `GetxController` with reactive states (`isLoading`, `errorMessage`, data `Rx` variables) and proper `onClose()` disposal.
6. **Implement Binding:** Create `<feature_name>_binding.dart` extending `Bindings` using `Get.lazyPut` for both the repository and controller.
7. **Implement View & Widgets:** Create `<feature_name>_view.dart` extending `GetView<<FeatureName>Controller>` supporting both Light & Dark themes (`#8E6CEF` primary) and handling **Loading, Empty, Error, and Data** states.
8. **Register Routes:** Add the route constant to `lib/core/utils/routes/app_routes.dart` and add the `GetPage` entry with its binding to `lib/core/utils/routes/app_pages.dart`.
9. **Analyze:** Run `flutter analyze` and fix any warnings or lint errors.