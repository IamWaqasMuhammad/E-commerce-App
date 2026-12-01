---
description: Review feature code against AGENT_RULES.md, ARCHITECTURE.md, and Light/Dark theme compliance
---

# Code & PR Review Workflow

Audit the modified files against `docs/AGENT_RULES.md` and `docs/ARCHITECTURE.md`:

1. **Dependency Check:** Verify `pubspec.yaml` contains no forbidden packages (Firebase, Riverpod, Bloc, Provider, `build_runner`, `freezed`, `json_serializable`).
2. **API Contract Check:** Confirm model fields and repository endpoints match the root API documentation file.
3. **Layer Separation Check:** Ensure Views only talk to Controllers, Controllers contain no `BuildContext` or direct `Supabase.instance.client` calls, and all data access lives in Repositories.
4. **GetX Lifecycle Check:** Verify `Get.lazyPut` is used in `Bindings`, `Obx` wraps only minimal leaf widgets, and all `TextEditingController`s are disposed in `onClose()`.
5. **Light & Dark Theme Check:** Flag any hardcoded `Color(0x...)`, `Colors.white`, or `Colors.black` inside `lib/features/` that breaks Light/Dark mode switching.
6. **UI State Check:** Confirm Loading, Empty, Error, and Data states are all handled.
7. **Static Analysis:** Run `flutter analyze` and report a concise pass/fail checklist with exact file paths for any fixes needed.