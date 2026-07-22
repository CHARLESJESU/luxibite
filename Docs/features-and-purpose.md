# Application Features & Purpose — LuxeBite Mobile App

LuxeBite Mobile is a cross-platform (Android/iOS/desktop/web via Flutter) restaurant ordering and management app. Built with **Flutter**, **Riverpod** (state management), **go_router** (navigation), and **Dio** (HTTP), backed by the same ASP.NET Core API used by the LuxeBite web app (`myfutureweb`).

This document mirrors `myfutureweb/Docs/features-and-purpose.md` in structure, but describes only what is actually implemented in this Flutter codebase — some AI features present on web (Sales Insights, AI "Generate Description") are **not yet built here**.

---

## 1. Project Purpose & Vision

Same core purpose as the web app: bridge boutique restaurants and their customers through a dedicated digital ordering experience, with a companion in-app suite for restaurant owners to manage menu, orders, and business health — but on-device, native mobile/desktop instead of browser.

---

## 2. Core Architecture & Concept

```
                  ┌─────────────────────────────────┐
                  │   LuxeBite Mobile App (Flutter) │
                  └────────────────┬────────────────┘
                                   │
                  ┌────────────────┴────────────────┐
                  ▼                                 ▼
      ┌───────────────────────┐         ┌───────────────────────┐
      │   Customer (User)     │         │   Restaurant Owner    │
      │   BottomNavShell       │         │   AdminBottomNavShell │
      └───────────┬───────────┘         └───────────┬───────────┘
                  │                                 │
                  ▼                                 ▼
      - Link to a Restaurant            - Link/Register Outlet
      - Browse Menu & Detail            - Menu, Orders, Users
      - Persistent Cart                 - Analytics Dashboard
      - Checkout & Order History        - Settings
      - In-app Chat Assistant           - In-app Insights Chat
```

### Key Concept: Dynamic Restaurant Linking
Same one-to-one customer↔restaurant link model as the web app: a user without a `linkedrestaurantcode` is routed to restaurant selection before they can browse a menu; admins without one are routed to `/admin-restaurant-select` to link or register an outlet.

---

## 3. Customer Portal Features (User Side)

Screens live under `lib/features/userside/`, shown inside `BottomNavShell` (`widgets/bottom_navigation/user_bottom_nav.dart`) after `/home`.

### A. Onboarding & Auth
*   **Splash Screen** (`features/splash/splash_screen.dart`) — initial route `/`, checks session before routing to `/auth` or `/home`.
*   **Login/Signup** (`features/auth/auth_screen.dart`, `sign_up_screen.dart`) at `/auth`, `/signup`.
*   **OTP Password Recovery** — `/forgot-password` → `/verify-otp` (email passed via `go_router` `state.extra`) → `/reset-password`.
*   **Restaurant Selection** (`features/userside/profile/restaurant_select_screen.dart`) — for users without a linked restaurant.

### B. Home & Menu
*   **Home Screen** (`features/userside/home/home_screen.dart`) — fetches order-analysis insight via `ApiService.getOrderAnalysis`.
*   **In-App Chat Assistant** (`features/userside/home/widgets/user_chat_bot.dart`, `user_chat_controller.dart`) — customer chatbot via `ApiService.postUserChat`.
*   **Menu Browsing** (`features/userside/menu/menu_screen.dart`, `menu_controller.dart`) — food list for the linked restaurant via `ApiService.getFoodMenu`.
*   **Smart Search** — `ApiService.postSmartSearch` backs a search bar on the menu screen (same backend endpoint the web app's `smartSearch` uses).
*   **Restaurant Detail** (`features/userside/restaurant/`) — restaurant profile view + its own menu screen variant.

### C. Cart & Checkout
*   **Cart** (`features/userside/cart/cart_screen.dart`).
*   **Checkout** (`features/userside/cart/checkout_screen.dart`) — places order via `ApiService.placeOrder`.

### D. Orders & Profile
*   **Order Tracking** (`features/userside/order/order_screen.dart`, `order_controller.dart`, `order_repository.dart`).
*   **Order History** (`features/userside/order_history/`).
*   **Profile** (`features/userside/profile/profile_screen.dart`, `personal_info_screen.dart`) — includes linked-restaurant detail view (`restaurant_detail_screen.dart`).
*   **Settings** (`features/userside/settings/settings_screen.dart`) at `/settings`.

---

## 4. Restaurant Owner Portal Features (Admin Side)

Screens live under `lib/features/adminside/`, shown inside `AdminBottomNavShell` (`widgets/bottom_navigation/admin_bottom_nav.dart`) after `/admin`.

### A. Onboarding: Restaurant Selection & Registration
*   **Select/Link Restaurant** (`admin_restaurant_select_screen.dart`, route `/admin-restaurant-select`) — lists restaurants via `GET {baseUrl}/api/Myfuture/{userCode}/adminrestaurantdetails`, links one via `ApiService.updateLinkedRestaurantCode`.
*   **Register New Restaurant** (`register_restaurant_screen.dart`, route `/register-restaurant`) — posts to `{baseUrl}/api/Myfuture/adminrestaurentregistration` directly via Dio (not through the shared `ApiService` class).

### B. Dashboard & Analytics
*   **Dashboard** (`dashboard/dashboard_screen.dart`, `dashboard_controller.dart`) at `/admin` — KPIs via `ApiService.getRestaurantOrderAnalytics`, plus **AI Sales Insights** (`ApiService.getSalesInsights`, fetched right after analytics loads) rendering insight tiles + a Quick Summary card (top item, peak hour, best month, revenue, orders).
*   **Analytics** (`analytics/analytics_screen.dart`, `analytics_controller.dart`) — charts via `fl_chart`, same `getRestaurantOrderAnalytics` data source.
*   **Admin Insights Chat** (`dashboard/admin_chat_screen.dart`, `chat_controller.dart`, route `/admin/chat`) — operational chatbot via `ApiService.postChat`.

### C. Menu, Orders, Users
*   **Menu Management** (`menu/menu_management_screen.dart`, `menu_management_controller.dart`, route `/admin/menu`, reachable via the admin drawer) — add/edit/delete food items via `ApiService.addFoodItem/editFoodItem/deleteFoodItem`, plus an AI **"Generate with AI"** button on the item form via `ApiService.generateDescription`.
*   **Order Management** (`orders/orders_screen.dart`, `orders_controller.dart`) — via `ApiService.getRestaurantOrders`.
*   **Linked Users** (`users/users_screen.dart`, `users_controller.dart`, route `/admin/users`) — read-only list via `ApiService.getRestaurantLinkedUsers`.
*   **Admin Profile** (`profile/admin_profile_screen.dart`, `admin_restaurant_detail_screen.dart`, route `/admin/profile`).

### D. Settings
*   Shared `/settings` route with the user side (`features/userside/settings/settings_screen.dart`) — includes a **Change Password** flow (verifies the current password via `AuthService.loginUser`, then calls `ApiService.changePassword`), matching web's `changePassword`.

---

## 5. Technical Framework Highlights

| Component | Technology | Benefit |
|-----------|------------|---------|
| **Core Framework** | Flutter (SDK ^3.10.4) | Single codebase for Android/iOS/desktop/web. |
| **State Management** | `flutter_riverpod` ^3.2.0 | Controller/state classes per feature (e.g. `home_controller.dart` + `home_state.dart`). |
| **Navigation** | `go_router` ^17.0.1 | Declarative routing (`lib/routes/app_routes.dart`), `state.extra` for passing data (e.g. OTP email). |
| **HTTP** | `dio` ^5.9.1 | All API calls; centralized in `core/services/featureapiconnection/api_service.dart`, base URL in `api_url.dart`. |
| **Charts** | `fl_chart` 0.66.0 | Analytics/dashboard charts. |
| **Animation** | `flutter_animate` ^4.5.2 | Screen/element animations. |
| **Storage** | `flutter_secure_storage` ^10.0.0 | Session/token persistence (secure, vs. web's plain `localStorage`). |
| **Localization** | `flutter_localizations` + `core/localization/*.json` | en/hi/ta translations — **no equivalent on the web app**. |
| **Responsive UI** | `sizer` ^3.1.3 | Screen-size-relative sizing. |

---

## 6. Known Gaps vs. Web App (`myfutureweb`)

All previously-listed gaps have been closed — this Flutter app now has parity with web on:
*   AI Sales Insights (`getSalesInsights`) on the dashboard.
*   AI "Generate Description" for menu items.
*   `changePassword` flow.
*   Menu Management (CRUD) screen at `/admin/menu`.

Conversely, this app has **no equivalent on web**: multi-language localization (en/hi/ta).
