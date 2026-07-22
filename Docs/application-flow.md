# Application Flow — myfutureapp ("Savor the Moment")

---

# USER SIDE

## 1. Splash Screen

| Field | Value |
|---|---|
| **Purpose** | Display branding, check stored session, redirect to correct area |
| **Route** | `/` |
| **Previous page** | None (entry point) |
| **Next pages** | `/auth` (no session), `/home` (regular user), `/admin` (owner with linked restaurant), `/admin-restaurant-select` (owner without link) |
| **APIs called** | None |

**Navigation conditions:**

| Condition | Destination |
|---|---|
| No data in secure storage | `/auth` |
| `isrestaurentowner == true` AND `linkedrestaurantcode` exists | `/admin` |
| `isrestaurentowner == true` AND no linked restaurant | `/admin-restaurant-select` (extra: userCode) |
| Regular user with data | `/home` |
| Storage read error | `/auth` (fallback) |

**Loading state:** 800 ms fade + scale animation plays while the 1-second minimum delay and storage read happen.  
**Error handling:** Any exception caught → navigate to `/auth`.

---

## 2. Auth Screen (Login)

| Field | Value |
|---|---|
| **Purpose** | Authenticate existing users (regular or admin) |
| **Route** | `/auth` |
| **Previous page** | `/` (SplashScreen), `/signup` (back), `/reset-password` (after reset) |
| **Next pages** | `/home`, `/admin`, `/admin-restaurant-select`, `RestaurantSelectScreen` |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Sign In" button | `POST /api/Myfuture/login` |

**Navigation conditions (on AuthSuccess):**

| Condition | Destination |
|---|---|
| `isRestaurantOwner` AND `linkedRestaurantCode` valid | `/admin` |
| `isRestaurantOwner` AND no link | `/admin-restaurant-select` |
| Regular user AND `linkedrestaurantcode` exists | `/home` |
| Regular user AND no linked restaurant | `RestaurantSelectScreen` (imperative push) |

**Validation:**
- Email and password fields must not be empty (inline check before API call)

**Loading state:** Button shows spinner and is disabled when `authState is AuthLoading`.  
**Error handling:** `AuthFailure` → `AppToast.failure(context, message)`.

---

## 3. Sign Up Screen (User Registration)

| Field | Value |
|---|---|
| **Purpose** | Register a new regular user account |
| **Route** | `/signup` |
| **Previous page** | `/auth` |
| **Next pages** | `/auth` (on success) |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Sign Up" button | `POST /api/Myfuture/signup` |

**Validation:**
- Password and confirm-password must match
- Password strength indicator: Weak (<6 chars), Medium (<10 chars), Strong (≥10 chars)
- All fields must be non-empty (enforced by password match check)

**Loading state:** Button shows spinner + disabled when `authState is AuthLoading`.  
**Error handling:** `AuthFailure` → `AppToast.failure()`. Success → `AppToast.success()` then `context.go('/auth')`.

---

## 4. Forgot Password Screen

| Field | Value |
|---|---|
| **Purpose** | Request an OTP to the user's email for password reset |
| **Route** | `/forgot-password` |
| **Previous page** | `/auth` |
| **Next pages** | `/verify-otp` (on success) |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Send Reset Link" | `POST /api/Myfuture/forgotpassword` |

**Validation:**
- Email field must not be empty
- Email must contain `@`

**Loading state:** `_isLoading` local state flag; button shows spinner.  
**Error handling:** Catch-all → `AppToast.failure('Failed to send OTP')`. Success (HTTP 200) → navigate to `/verify-otp` with `email` as `extra`.

---

## 5. Verify OTP Screen

| Field | Value |
|---|---|
| **Purpose** | Validate the 6-digit OTP sent to the user's email |
| **Route** | `/verify-otp` |
| **Previous page** | `/forgot-password` |
| **Next pages** | `/reset-password` (on success) |
| **Parameters** | `email` — received from `state.extra as String` |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Verify OTP" | `POST /api/Myfuture/verify-otp` |

**Validation:**
- OTP field must not be empty
- OTP must be exactly 6 digits (numeric input formatter enforced)

**Loading state:** `_isLoading` local flag; button shows spinner.  
**Error handling:** Exception → `AppToast.failure('Invalid OTP')`. Success (HTTP 200) → `context.pushReplacement('/reset-password', extra: email)`.

---

## 6. Reset Password Screen

| Field | Value |
|---|---|
| **Purpose** | Set a new password after OTP verification |
| **Route** | `/reset-password` |
| **Previous page** | `/verify-otp` |
| **Next pages** | `/auth` (on success) |
| **Parameters** | `email` — received from `state.extra as String` |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Reset Password" | `POST /api/Myfuture/reset-password` |

**Validation:**
- Both password fields must be filled
- Passwords must match
- New password must be at least 6 characters

**Loading state:** `_isLoading` local flag.  
**Error handling:** Exception → `AppToast.failure()`. Success (HTTP 200) → `context.go('/auth')`.

---

## 7. Restaurant Select Screen (User)

| Field | Value |
|---|---|
| **Purpose** | Allow a newly logged-in user to link themselves to a restaurant |
| **Route** | Imperative push via `Navigator.pushReplacement` (not a named route) |
| **Previous page** | `/auth` (login with no linked restaurant) |
| **Next pages** | `/home` (after linking) |

**APIs called:**

| Trigger | API |
|---|---|
| On screen init / select | `GET /api/Myfuture/adminrestaurantdetails` (fetch restaurants list) |
| Tap "Confirm" / link action | `PUT /api/Myfuture/user/{userCode}/linkedrestaurantcode` |

**Validation:** A restaurant must be selected before confirming.  
**Error handling:** Not Implemented (file size suggests basic Dio error handling).

---

## 8. Home Screen

| Field | Value |
|---|---|
| **Purpose** | User dashboard — shows order analysis/stats and AI chat |
| **Route** | `/home` (tab 0 of `BottomNavShell`) |
| **Previous page** | `/auth` (login) or SplashScreen |
| **Next pages** | Menu, Order History, Profile (via tabs); `/settings` (from profile or app bar) |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init (postFrameCallback) | `GET /api/user/order-analysis?usercode={usercode}` |
| Pull-to-refresh | Same endpoint (forceRefresh = true) |
| User chat message | `POST /api/admin/chat` |

**Loading state:** `homeState.isLoading` → shows loading indicator. `userChatState.isLoading` → chat input disabled.  
**Error handling:** `homeState.errorMessage` displayed in UI. Chat errors shown inline.

---

## 9. Menu Screen

| Field | Value |
|---|---|
| **Purpose** | Browse food menu by category; search using AI smart search |
| **Route** | `/home` tab 1 |
| **Previous page** | Home (tab switch) |
| **Next pages** | Cart screen (add item), Food detail |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/{restaurantCode}/foodmenu` |
| Smart search submit | `POST /api/search/smart` |

**Validation:** Smart search requires a non-empty query.  
**Loading state:** `menuState.isLoading` → shimmer/spinner. `menuState.isSmartSearching` → search spinner.  
**Error handling:** `menuState.errorMessage` shown in UI.

---

## 10. Order History Screen

| Field | Value |
|---|---|
| **Purpose** | View list of past orders with status filter |
| **Route** | `/home` tab 2 |
| **Previous page** | Home or Menu (tab switch) |
| **Next pages** | Order detail (Not Implemented — `Order Detail/` folder exists but details unknown) |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/user/{userCode}/orders` |
| Pull-to-refresh | Same endpoint (forceRefresh = true) |

**Loading state:** `orderHistoryState.isLoading` → spinner.  
**Error handling:** `orderHistoryState.errorMessage` shown in UI.  
Orders sorted newest-first by `createdDate`.  
Status filter available via `setFilterStatus()`.

---

## 11. Profile Screen (User)

| Field | Value |
|---|---|
| **Purpose** | Show user profile info, manage restaurant link, settings, logout |
| **Route** | `/home` tab 3 |
| **Previous page** | Home, Menu, or Order History (tab switch) |
| **Next pages** | `/settings`, `PersonalInfoScreen`, `RestaurantDetailScreen` |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/user/{userCode}/details` |
| Restaurant detail section | `GET /api/Myfuture/restaurant/{restaurantCode}/restaurantdetails` |

**Loading state:** `profileState.isLoading`.  
**Error handling:** `profileState.errorMessage` shown.

---

## 12. Cart Screen

| Field | Value |
|---|---|
| **Purpose** | Review selected menu items, adjust quantities, proceed to checkout |
| **Route** | Pushed from Menu screen (not a named GoRouter route) |
| **Previous page** | Menu screen |
| **Next pages** | `CheckoutScreen` |

**APIs called:** None (cart is local state).  
**Loading state:** None at cart level.

---

## 13. Checkout Screen

| Field | Value |
|---|---|
| **Purpose** | Enter delivery address and confirm order |
| **Route** | Pushed from Cart screen |
| **Previous page** | Cart screen |
| **Next pages** | Order History (after order placed) |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Place Order" | `POST /api/Myfuture/placeorder` |

**Validation:**
- Delivery address must be filled
- Cart must not be empty

**Loading state:** Local loading flag during API call.  
**Error handling:** Dio exception caught → failure toast.

---

## 14. Settings Screen

| Field | Value |
|---|---|
| **Purpose** | Change theme, language, view local storage contents |
| **Route** | `/settings` |
| **Previous page** | Profile screen (or anywhere with a settings link) |
| **Next pages** | Back to previous screen |

**APIs called:** None  
**State interactions:**
- `themeProvider.notifier.setThemeMode()` — changes app theme live
- `localeProvider.notifier.setLocale()` — changes app language live
- `storageServiceProvider.get()` — reads and displays current secure storage (debug feature)

---

---

# ADMIN SIDE

## 1. Admin Sign Up Screen

| Field | Value |
|---|---|
| **Purpose** | Register a new restaurant owner (admin) account |
| **Route** | `/admin-signup` |
| **Previous page** | `/auth` |
| **Next pages** | `/auth` (on success) |

**APIs called:**

| Trigger | API |
|---|---|
| Tap "Sign Up" | `POST /api/Myfuture/adminsignup` |

**Validation:** Same as user signup — password match, strength indicator.  
**Error handling:** `AuthFailure` → `AppToast.failure()`. Success → navigate to `/auth`.

---

## 2. Admin Restaurant Select Screen

| Field | Value |
|---|---|
| **Purpose** | Allow a new admin to select which restaurant to manage |
| **Route** | `/admin-restaurant-select` |
| **Previous page** | SplashScreen or `/auth` |
| **Next pages** | `/admin` (after linking), `/register-restaurant` (create new) |
| **Parameters** | `userCode` from `state.extra` |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/{userCode}/adminrestaurantdetails` |
| Tap "Link Restaurant" | `PUT /api/Myfuture/user/{userCode}/linkedrestaurantcode` |

**Navigation conditions:**
- Link success → updates local storage `linkedrestaurantcode` → `context.go('/admin')`
- "Create new restaurant" button → `context.go('/register-restaurant', extra: userCode)`

**Loading state:** `_isLoading` for initial load, `_isLinking` for link action.

---

## 3. Register Restaurant Screen

| Field | Value |
|---|---|
| **Purpose** | Create and register a new restaurant |
| **Route** | `/register-restaurant` |
| **Previous page** | `/admin-restaurant-select` |
| **Next pages** | `/admin` (on success) |
| **Parameters** | `userCode` from `state.extra` |

**APIs called:** Not Implemented (file exists at 15 KB; specific endpoint not determinable from available code).

---

## 4. Admin Dashboard Screen

| Field | Value |
|---|---|
| **Purpose** | Overview of restaurant order analytics — charts, summary cards |
| **Route** | `/admin` (tab 0 of `AdminBottomNavShell`) |
| **Previous page** | `/admin-restaurant-select` or SplashScreen |
| **Next pages** | Analytics, Orders (via tabs); `/admin/chat`, `/admin/users`, `/admin/profile` |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init (postFrameCallback) | `GET /api/Myfuture/restaurant/{restaurantCode}/orderanalytics` |

**Loading state:** `dashboardState.isLoading` → spinner.  
**Error handling:**
- `dashboardState.errorMessage` shown
- `dashboardState.isRestaurantNotFound` → special "restaurant not found" UI state

---

## 5. Admin Analytics Screen

| Field | Value |
|---|---|
| **Purpose** | Detailed order analytics charts (uses `fl_chart`) |
| **Route** | `/admin` tab 1 |
| **Previous page** | Dashboard (tab switch) |
| **Next pages** | Orders (tab switch) |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/restaurant/{restaurantCode}/orderanalytics` |

Same endpoint as Dashboard — two separate controller instances.  
**Loading state:** `analyticsState.isLoading` → spinner.

---

## 6. Admin Orders Screen

| Field | Value |
|---|---|
| **Purpose** | View all orders placed at the restaurant |
| **Route** | `/admin` tab 2 |
| **Previous page** | Dashboard or Analytics (tab switch) |
| **Next pages** | Order detail (Not Implemented) |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/{restaurantCode}/orders` |

**Loading state:** `ordersState.isLoading` → spinner.  
**Error handling:** `ordersState.errorMessage` shown in UI.

---

## 7. Admin Users Screen

| Field | Value |
|---|---|
| **Purpose** | View users linked to the restaurant |
| **Route** | `/admin/users` |
| **Previous page** | Dashboard (via navigation action) |
| **Next pages** | Back |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/restaurant/{restaurantCode}/linkedusers` |

**Loading state:** `usersState.isLoading`.  
**Search:** Local text filter via `updateSearchQuery()` — no additional API call.

---

## 8. Admin Chat Screen

| Field | Value |
|---|---|
| **Purpose** | AI assistant chat for admin (restaurant context) |
| **Route** | `/admin/chat` |
| **Previous page** | Dashboard (via floating action or navigation) |
| **Next pages** | Back to Dashboard |

**APIs called:**

| Trigger | API |
|---|---|
| Send message | `POST /api/admin/chat` |

**Payload includes:** `restaurantCode`, `message`, `chatHistory` (all prior messages as `[{role, content}]`)  
**Loading state:** `chatState.isLoading` — message input disabled.  
**Error handling:** `chatState.errorMessage` shown inline.

---

## 9. Admin Profile Screen

| Field | Value |
|---|---|
| **Purpose** | Show admin user details, restaurant info, logout |
| **Route** | `/admin/profile` |
| **Previous page** | Dashboard navigation |
| **Next pages** | `PersonalInfoScreen`, `AdminRestaurantDetailScreen`, `/auth` (logout) |

**APIs called:**

| Trigger | API |
|---|---|
| Screen init | `GET /api/Myfuture/user/{userCode}/details` |

Uses same `profileControllerProvider` as user profile.  
Fallback: reads name/email directly from secure storage if API data unavailable.

---

---

# Navigation Flow Diagram

```mermaid
flowchart TD
    A([App Launch]) --> B[SplashScreen /]
    B -->|No session| C[AuthScreen /auth]
    B -->|Owner + linked restaurant| J[AdminBottomNavShell /admin]
    B -->|Owner + no restaurant| K[AdminRestaurantSelectScreen /admin-restaurant-select]
    B -->|Regular user| G[BottomNavShell /home]

    C -->|Sign Up link| D[SignUpScreen /signup]
    C -->|Admin Sign Up link| E[AdminSignUpScreen /admin-signup]
    C -->|Forgot Password link| F[ForgotPasswordScreen /forgot-password]
    C -->|Login success - regular user + linked| G
    C -->|Login success - regular user + no link| RS[RestaurantSelectScreen]
    C -->|Login success - owner + linked| J
    C -->|Login success - owner + no link| K

    D -->|Success| C
    E -->|Success| C
    F -->|OTP sent| OTP[VerifyOtpScreen /verify-otp]
    OTP -->|OTP verified| RP[ResetPasswordScreen /reset-password]
    RP -->|Password reset| C

    RS -->|Restaurant linked| G

    G --- TAB1[HomeScreen]
    G --- TAB2[MenuScreen]
    G --- TAB3[OrderHistoryScreen]
    G --- TAB4[ProfileScreen]

    TAB2 -->|Add to cart| CART[CartScreen]
    CART -->|Checkout| CHK[CheckoutScreen]
    CHK -->|Order placed| TAB3

    TAB4 -->|Settings| SET[SettingsScreen /settings]
    TAB4 -->|Restaurant detail| RD[RestaurantDetailScreen]
    TAB4 -->|Personal info| PI[PersonalInfoScreen]
    TAB4 -->|Logout| C

    K -->|Restaurant selected + linked| J
    K -->|Create new restaurant| REG[RegisterRestaurantScreen /register-restaurant]
    REG -->|Success| J

    J --- ATAB1[AdminDashboardScreen]
    J --- ATAB2[AdminAnalyticsScreen]
    J --- ATAB3[AdminOrdersScreen]

    ATAB1 -->|AI Chat button| ACHAT[AdminChatScreen /admin/chat]
    ATAB1 -->|Users button| AUSERS[AdminUsersScreen /admin/users]
    ATAB1 -->|Profile button| APROFILE[AdminProfileScreen /admin/profile]

    APROFILE -->|Logout| C
    APROFILE -->|Personal info| PI
```

---

## Screen Transition Summary

| From | To | Trigger |
|---|---|---|
| Splash | Auth | No session |
| Splash | Home | Regular user session |
| Splash | Admin | Owner + linked restaurant |
| Splash | AdminRestaurantSelect | Owner + no restaurant |
| Auth | Home | Login success (user + linked) |
| Auth | RestaurantSelect | Login success (user + no link) |
| Auth | Admin | Login success (owner + linked) |
| Auth | AdminRestaurantSelect | Login success (owner + no link) |
| Auth | SignUp | Tap "Sign Up" |
| Auth | AdminSignUp | Tap admin sign up link |
| Auth | ForgotPassword | Tap "Forgot Password?" |
| SignUp | Auth | Success |
| ForgotPassword | VerifyOTP | OTP sent (HTTP 200) |
| VerifyOTP | ResetPassword | OTP verified (HTTP 200) |
| ResetPassword | Auth | Password reset (HTTP 200) |
| Home (Profile tab) | Settings | Tap settings |
| Home (Profile tab) | Auth | Logout |
| Menu | Cart | Add item |
| Cart | Checkout | Tap checkout |
| Checkout | OrderHistory | Order placed |
| AdminRestaurantSelect | Admin | Link successful |
| AdminRestaurantSelect | RegisterRestaurant | Create new |
| RegisterRestaurant | Admin | Registration success |
| AdminDashboard | AdminChat | Chat button |
| AdminDashboard | AdminUsers | Users button |
| AdminDashboard | AdminProfile | Profile button |
| AdminProfile | Auth | Logout |
