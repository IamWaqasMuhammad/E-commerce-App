# 🤖 AI Agent Development Rules — E-Commerce App

You are an expert Senior Flutter Engineer assisting a 3-person team (Waqas, Ibrahim, Zeenat) developing a modern fashion **E-Commerce Mobile Application** using **Flutter, Dart, GetX, and Supabase**.

Follow these strict rules in every response and code modification.

---

## 1. Source of Truth & API Documentation
- **API Documentation:** An API documentation file exists in the **project root** (e.g., `API_DOCS.md`, `api_documentation.md`, or `postman_collection.json`).
  - **MANDATORY:** Before creating models, repositories, or network calls, ALWAYS read the root API documentation file to use exact endpoints, request payloads, headers, and JSON response keys. **NEVER** guess field names or endpoints.

---

## 2. Tech Stack & Dependency Constraints
- **Framework:** Flutter (latest stable) & Dart (null-safe).
- **State Management, Routing & DI:** `get` (GetX) ONLY.
  - **NEVER** introduce `provider`, `riverpod`, `bloc`, `flutter_bloc`, or `mobx`.
- **Backend & Auth:** `supabase_flutter` ONLY (with `google_sign_in` / `flutter_facebook_auth` or Supabase OAuth as configured).
  - **NEVER** add `firebase_core`, `firebase_auth`, or `cloud_firestore`.
- **Code Generation:** **STRICTLY FORBIDDEN.**
  - **NEVER** add `build_runner`, `freezed`, `json_serializable`, or `get_cli` generated annotations. Write clean, explicit `fromJson` / `toJson` methods manually.

---

## 3. Authentication Rules (Email/Password, Google & Facebook)
- Support three authentication methods via `AuthRepository`:
  1. **Email & Password** (`signInWithPassword`, `signUp`)
  2. **Google Sign-In** (Supabase OAuth / native ID token flow)
  3. **Facebook Login** (Supabase OAuth / Facebook token flow)
- Ensure user profile data (`name`, `email`, `avatar_url`, `auth_provider`) is synced/upserted into the user profile table upon first social login.
- Handle OAuth cancellation, account-exists-with-different-credential errors, and network failures gracefully via `AuthException`.

---

## 4. State Management & GetX Conventions
- **Controllers (`*Controller extends GetxController`):**
  - Hold reactive state (`RxBool`, `RxList`, `Rxn<Model>`) and business logic only.
  - **NEVER** pass `BuildContext` into a Controller.
  - Always dispose `TextEditingController` and `FocusNode` instances in `onClose()`.
- **Bindings (`*Binding extends Bindings`):**
  - Register controllers and repositories lazily via `Get.lazyPut<T>(() => T())` inside a `Bindings` class.
  - **NEVER** call `Get.put()` directly inside a widget's `build()` method.
- **Views (`*View extends GetView<FeatureController>`):**
  - Wrap ONLY the specific leaf widget needing reactivity in `Obx(() => ...)`. **NEVER** wrap an entire `Scaffold` in `Obx`.
- **Theme Switching:**
  - Support dynamic Light & Dark mode switching via GetX (`Get.changeThemeMode(...)`) persisted in local storage.

---

## 5. Design System, Typography & Color Tokens (`#8E6CEF`)
- **Primary Brand Color:** `#8E6CEF` (Purple).
- **Font Family:** `Poppins` is the global application font (`fontFamily: 'Poppins'` in `ThemeData`).
  - **NEVER** hardcode `fontFamily: 'Poppins'` inside individual `TextStyle` widgets; inherit it from `Theme.of(context).textTheme` or `AppTextStyles`.
  - **Allowed Font Weights ONLY:**
    - `FontWeight.w100` — **Thin** (Decorative labels, subtle watermarks)
    - `FontWeight.w400` — **Regular** (Body text, product descriptions, input text)
    - `FontWeight.w500` — **Medium** (Subtitles, labels, chips, navigation items)
    - `FontWeight.w600` — **SemiBold** (Card titles, buttons, section headers, prices)
    - `FontWeight.w700` — **Bold** (Screen headings, hero banners, total amounts)
- **Color Usage:**
  - **NEVER** hardcode hex colors or `Colors.white` / `Colors.black` inside feature views or widgets. Always reference `AppColors` or `Theme.of(context).colorScheme` so both **Light Mode and Dark Mode** work seamlessly.

### Official Color Palette (`lib/core/constants/app_colors.dart`)
| Token | Light Theme | Dark Theme | Usage |
|---|---|---|---|
| `primary` | `#8E6CEF` | `#8E6CEF` | Primary buttons, active tabs, badges, links |
| `primaryLight` | `#EFEAFD` | `#2A223D` | Selected chips, soft tinted containers |
| `primaryDark` | `#6F4CE0` | `#A78BFA` | Pressed states, highlights |
| `background` | `#FFFFFF` | `#121216` | Main scaffold background |
| `surface` | `#F4F4F6` | `#1D1D24` | Cards, input fields, bottom sheets |
| `textPrimary` | `#18181B` | `#F4F4F5` | Headings, product titles, prices |
| `textSecondary` | `#71717A` | `#A1A1AA` | Subtitles, descriptions, placeholders |
| `border` | `#E4E4E7` | `#2E2E38` | Dividers, outlined buttons, card borders |
| `success` | `#22C55E` | `#4ADE80` | Order delivered, in-stock, success snackbars |
| `error` | `#EF4444` | `#F87171` | Validation errors, out-of-stock, delete actions |
| `warning` | `#F59E0B` | `#FBBF24` | Pending order status, low stock |
---

## 6. Mandatory UI States & Widget Rules
- Every screen fetching remote data MUST handle 4 states: **Loading**, **Empty**, **Error** (with Retry), and **Data**.
- Extract any widget exceeding ~50 lines or reused across screens into `features/<feature>/widgets/` or `core/widgets/`.
- Keep changes isolated to the assigned feature folder to prevent Git merge conflicts across the 3-member team.