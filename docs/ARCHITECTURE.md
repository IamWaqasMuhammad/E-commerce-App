# 🏗️ System Architecture — E-Commerce App

## 1. Architectural Pattern
This application implements a **Feature-First Layered Architecture** powered by **GetX** (Presentation, DI & Routing) and **Supabase + REST APIs** (Backend & Auth).

- **Brand Identity:** Primary `#8E6CEF` with full **Light & Dark Theme** support.
- **API Contract:** Defined in the **API documentation file in the project root** — all models and repositories must strictly align with its schemas.

---

## 2. Directory Structure

```text
lib/
├── core/
│   ├── constants/
│   │   ├── api_constants.dart       # Base URLs, endpoints (from root API docs), Supabase keys
│   │   ├── app_colors.dart          # Light & Dark color tokens (#8E6CEF primary)
│   │   ├── app_strings.dart         # Static UI text & error messages
│   │   └── app_theme.dart           # ThemeData.light() & ThemeData.dark()
│   ├── models/
│   │   ├── user_model.dart          # User profile & auth provider metadata
│   │   ├── product_model.dart       # Product, sizes, colors, variants
│   │   ├── category_model.dart      # Product categories
│   │   ├── cart_item_model.dart     # Cart item + selected size/color + qty
│   │   └── order_model.dart         # Order summary, items, status, COD details
│   ├── services/
│   │   ├── supabase_service.dart    # Supabase client & OAuth session listener
│   │   ├── api_service.dart         # HTTP/REST client wrapper (if external REST APIs used)
│   │   └── storage_service.dart     # Local persistence (theme mode, tokens, cache)
│   ├── utils/
│   │   ├── routes/
│   │   │   ├── app_routes.dart      # Route name constants
│   │   │   └── app_pages.dart       # GetPage list mapping routes -> views + bindings
│   │   └── helpers/
│   │       ├── ui_helpers.dart      # Standardized snackbars, loaders, dialogs
│   │       └── validators.dart      # Email, password, phone, address validators
│   └── widgets/                     # Shared widgets (CustomButton, ProductCard, SocialAuthButton)
│
├── features/
│   ├── splash/
│   ├── authentication/              # Email/Password, Google, Facebook auth
│   │   ├── binding/
│   │   ├── controller/
│   │   ├── repository/
│   │   ├── view/
│   │   └── widgets/
│   ├── home/
│   ├── categories/
│   ├── product_details/
│   ├── search/
│   ├── wishlist/
│   ├── cart/
│   ├── checkout/
│   └── profile/                     # Includes user profile, theme toggle & order history
│
└── main.dart                        # Initializes services & GetMaterialApp (light/dark themes)
```

---

## 3. Unidirectional Data Flow

```text
┌───────────────────┐
│   View (*View)    │  ──► Observes Rx state via Obx(); adapts to Light/Dark Theme
└─────────┬─────────┘
          │ calls methods
          ▼
┌───────────────────┐
│    Controller     │  ──► Manages Rx state, form validation & UI state transitions
└─────────┬─────────┘
          │ calls async methods
          ▼
┌───────────────────┐
│    Repository     │  ──► Executes Supabase / REST API calls per root API docs
└─────────┬─────────┘
          │ queries / auth
          ▼
┌───────────────────┐
│ Supabase / APIs   │  ──► Auth (Email, Google, Facebook), DB & REST endpoints
└───────────────────┘
```

---

## 4. Feature Modules & Responsibilities

| Feature | Key Responsibilities |
|---|---|
| `splash` | Check active Supabase session & saved theme mode; route to `/home` or `/login` |
| `authentication` | Email/Password login & signup, **Google Sign-In**, **Facebook Login**, password reset |
| `home` | Featured banners, horizontal categories, popular/new-arrival product grids |
| `categories` | Browse & filter products by category, price, size, and color |
| `product_details` | Image carousel, size & color selector, description, add to cart/wishlist |
| `search` | Debounced search bar with recent searches and filtered results |
| `wishlist` | Save/remove favorite items synced with backend |
| `cart` | Quantity stepper, item removal, promo/subtotal summary |
| `checkout` | Shipping address form, order review, **Cash on Delivery (COD)** placement |
| `profile` | User profile info, Light/Dark theme switch, order history & status tracking, logout |

---

## 5. Checklist for Agents Scaffolding Any Feature
1. **Check Root API Docs:** Verify endpoint paths and JSON keys before writing code.
2. **Model:** Create/update manual `fromJson` / `toJson` model in `lib/core/models/`.
3. **Repository:** Encapsulate all data/auth calls in `lib/features/<feature>/repository/<feature>_repository.dart`.
4. **Controller:** Create `lib/features/<feature>/controller/<feature>_controller.dart` extending `GetxController`.
5. **Binding:** Register Repository + Controller lazily in `lib/features/<feature>/binding/<feature>_binding.dart`.
6. **View & Widgets:** Build UI using `AppColors` / `Theme.of(context)` (supporting Light & Dark mode) and handle Loading, Empty, Error, and Data states.
7. **Routes:** Register route in `app_routes.dart` and `app_pages.dart`.