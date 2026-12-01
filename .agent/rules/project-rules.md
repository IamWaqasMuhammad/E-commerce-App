---
trigger: always_on
---

# Antigravity Workspace Rules

Always follow `docs/AGENT_RULES.md`, `docs/ARCHITECTURE.md`, and the API documentation file in the project root when generating plans, artifacts, or code edits.

1. **API Docs First:** Read the root API documentation file before creating models, repositories, or API constants. Never guess field names or endpoints.
2. **Stack Lock:** Flutter + GetX + Supabase only (Email/Password, Google, Facebook auth). Reject Firebase, Riverpod, Bloc, and `build_runner`.
3. **Theme Compliance:** Primary color is `#8E6CEF`. Never hardcode hex values or `Colors.white`/`Colors.black` in feature views—support both Light and Dark themes via `AppColors` and `Theme.of(context)`.
4. **Feature Isolation:** Keep changes scoped to the target feature folder (`binding/`, `controller/`, `repository/`, `view/`, `widgets/`) to prevent merge conflicts across the 3-member team (Waqas, Ibrahim, Zeenat).
5. **4-State UI Requirement:** Every data-fetching view must handle Loading, Empty, Error (with Retry), and Data states.
6. **Verification:** Before marking any task complete, verify named route registration in `app_pages.dart` and run `flutter analyze`.