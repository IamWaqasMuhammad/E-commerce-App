# 🛍️ E Commerce App

A modern **E-Commerce Mobile Application** developed using Flutter and Dart. The app provides users with a simple and convenient shopping experience, allowing them to explore products, manage their wishlist and shopping cart, and place orders.

This project is being developed as a university semester project by a team of three members.

## ✨ Features

- **User Authentication:** User registration and login.
- **Home Screen:** Explore featured products and categories.
- **Product Categories:** Browse products by category.
- **Product Details:** View product images, descriptions, sizes, colours, and prices.
- **Search Products:** Find products easily.
- **Wishlist:** Save and manage favourite products.
- **Shopping Cart:** Add, remove, and update product quantities.
- **Checkout:** Enter delivery details and review orders.
- **Payment Options:** Cash on Delivery (initially).
- **Order Management:** Place orders and view order status.
- **User Profile:** Manage user account information.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform app development |
| Dart | Programming language |
| GetX | State management, navigation, and dependency injection |
| Supabase | Backend services and authentication |
| REST APIs | API communication |
| Git & GitHub | Version control and collaboration |

## 🏗️ Project Architecture

The project follows a **Feature-First Architecture** to keep the code organized, modular, and maintainable.

```text
lib/
├── core/
│   ├── constants/
│   ├── services/
│   ├── utils/
│   │   └── routes/
│   └── models/
│
├── features/
│   ├── authentication/
│   │   ├── binding/
│   │   ├── controller/
│   │   ├── view/
│   │   └── widgets/
│   │
│   ├── home/
│   ├── categories/
│   ├── product_details/
│   ├── search/
│   ├── wishlist/
│   ├── cart/
│   ├── checkout/
│   └── profile/
│
└── main.dart
```

Each feature has its own bindings, controllers, views, and reusable widgets.

## 📱 Planned Screens

1. Splash Screen
2. Authentication
3. Home Screen
4. Categories & Products
5. Product Details
6. Search
7. Wishlist
8. Shopping Cart
9. Checkout & Payment
10. Profile & Orders

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Supabase project configuration

### Installation

1. Clone the repository:

```bash
git clone https://github.com/IamWaqasMuhammad/ZAYRA-Shopping-App-Semester-Project.git
```

2. Navigate to the project directory:

```bash
cd ZAYRA-Shopping-App-Semester-Project
```

3. Install dependencies:

```bash
flutter pub get
```

4. Configure Supabase and the REST API for your Flutter application:

   - Copy `.env.example` to `.env` (PowerShell: `Copy-Item .env.example .env`; macOS/Linux: `cp .env.example .env`).
   - Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` to your Supabase project URL and public publishable key. Never use a service-role or secret key in the app.
   - Keep `SUPABASE_REDIRECT_URL` consistent with your Supabase Auth redirect settings, and configure `API_BASE_URL` and `API_TIMEOUT_SECONDS` for the intended backend.
   - Keep `.env` private; it is excluded from Git.

5. Run the application:

```bash
flutter run
```

## 👨‍💻 Development Team

| Name | Role |
|---|---|
| Waqas Muhammad | Project Lead |
| Muhammad Ibrahim | Team Member |
| Zeenat Ullah | Team Member |

## 🎯 Project Objective

The main objective of this project is to develop a user-friendly fashion shopping application that demonstrates practical Flutter development, state management, Supabase integration, REST API communication, and collaborative software development.

---

**Developed with 💙 using Flutter & Dart.**