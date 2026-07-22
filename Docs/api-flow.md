# API Flow — myfutureapp ("Savor the Moment")

> **Base URL:** `https://myfuture-dotnet.fly.dev`  
> **HTTP Client:** Dio (no interceptors configured)  
> **Authentication:** No Bearer token / JWT. Backend validates by `userCode` in URL path or request body.  
> **Token injection:** Not Implemented  
> **Refresh token flow:** Not Implemented

---

## 1. Complete API Inventory

| # | Feature / Page | Method | Endpoint | Auth Required |
|---|---|---|---|---|
| 1 | Login | POST | `/api/Myfuture/login` | No |
| 2 | User Sign Up | POST | `/api/Myfuture/signup` | No |
| 3 | Admin Sign Up | POST | `/api/Myfuture/adminsignup` | No |
| 4 | Forgot Password | POST | `/api/Myfuture/forgotpassword` | No |
| 5 | Verify OTP | POST | `/api/Myfuture/verify-otp` | No |
| 6 | Reset Password | POST | `/api/Myfuture/reset-password` | No |
| 7 | Get Food Menu | GET | `/api/Myfuture/{restaurantCode}/foodmenu` | No |
| 8 | Smart Search | POST | `/api/search/smart` | No |
| 9 | Get User Orders | GET | `/api/Myfuture/user/{userCode}/orders` | No |
| 10 | Get Food Details | GET | `/api/Myfuture/{restaurantCode}/fooddetails/{foodCode}` | No |
| 11 | Get User Details | GET | `/api/Myfuture/user/{userCode}/details` | No |
| 12 | Get Restaurant Details | GET | `/api/Myfuture/restaurant/{restaurantCode}/restaurantdetails` | No |
| 13 | Update Linked Restaurant | PUT | `/api/Myfuture/user/{userCode}/linkedrestaurantcode` | No |
| 14 | Get Admin Restaurant Details | GET | `/api/Myfuture/adminrestaurantdetails` | No |
| 15 | Get Admin Restaurants by User | GET | `/api/Myfuture/{userCode}/adminrestaurantdetails` | No |
| 16 | Place Order | POST | `/api/Myfuture/placeorder` | No |
| 17 | Get Order Analysis (User) | GET | `/api/user/order-analysis` | No |
| 18 | Get Restaurant Order Analytics | GET | `/api/Myfuture/restaurant/{restaurantCode}/orderanalytics` | No |
| 19 | Get Restaurant Orders (Admin) | GET | `/api/Myfuture/{restaurantCode}/orders` | No |
| 20 | Get Restaurant Linked Users | GET | `/api/Myfuture/restaurant/{restaurantCode}/linkedusers` | No |
| 21 | Admin Chat | POST | `/api/admin/chat` | No |
| 22 | User Chat | POST | `/api/admin/chat` | No |

> **Note:** All APIs share the same base URL. No API uses authentication headers based on the current implementation.

---

## 2. API Details

---

### API 1 — Login

| Field | Value |
|---|---|
| **Feature / Page** | AuthScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/login` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `useremail` | String | Yes | User input (email text field) |
| `userpassword` | String | Yes | User input (password text field) |

**Response Model (on success):**

| Field | Type | Notes |
|---|---|---|
| `statusCode` | int / String | 200 = success |
| `status` | String | "success" or "true" |
| `statusDescription` | String | Error message if failed |
| `responseData` | Map | User object (saved to secure storage) |
| `responseData.usercode` | String | User identifier |
| `responseData.isrestaurentowner` | bool | Role flag |
| `responseData.linkedrestaurantcode` | String | Associated restaurant |
| `responseData.username` | String | Display name |
| `responseData.useremail` | String | Email |

**Post-response actions:**
1. `storageService.save(responseData)` — saves all fields except `userpassword`
2. Navigate based on role and `linkedrestaurantcode`

---

### API 2 — User Sign Up

| Field | Value |
|---|---|
| **Feature / Page** | SignUpScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/signup` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `username` | String | Yes | User input (full name) |
| `useremail` | String | Yes | User input (email) |
| `phoneNumber` | String | Yes | User input (contact number) |
| `address.buildingNameandstreet` | String | Yes | User input |
| `address.area` | String | No | Empty string (Not Implemented in form) |
| `address.city` | String | No | Empty string (Not Implemented in form) |
| `address.state` | String | No | Empty string (Not Implemented in form) |
| `address.country` | String | No | Empty string (Not Implemented in form) |
| `address.pincode` | String | No | Empty string (Not Implemented in form) |
| `userpassword` | String | Yes | User input (password) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `statusCode` | int / String | 200 = success |
| `statusDescription` | String | Error message if failed |

**On success:** `AppToast.success()` → navigate to `/auth`.

---

### API 3 — Admin Sign Up

| Field | Value |
|---|---|
| **Feature / Page** | AdminSignUpScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/adminsignup` |
| **Auth Required** | No |

**Request Model:** Identical structure to User Sign Up (API 2).

**Response Model:** Identical structure to User Sign Up.

**On success:** Navigate to `/auth`.

---

### API 4 — Forgot Password

| Field | Value |
|---|---|
| **Feature / Page** | ForgotPasswordScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/forgotpassword` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `email` | String | Yes | User input (email field) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| HTTP status | int | 200 = OTP sent |

**On success (HTTP 200):** Navigate to `/verify-otp` with `email` as `extra`.

---

### API 5 — Verify OTP

| Field | Value |
|---|---|
| **Feature / Page** | VerifyOtpScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/verify-otp` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `email` | String | Yes | Route param (from `state.extra`) |
| `otp` | String | Yes | User input (6-digit numeric) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| HTTP status | int | 200 = OTP valid |

**On success:** `context.pushReplacement('/reset-password', extra: email)`.

---

### API 6 — Reset Password

| Field | Value |
|---|---|
| **Feature / Page** | ResetPasswordScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/reset-password` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `email` | String | Yes | Route param (from `state.extra`) |
| `newPassword` | String | Yes | User input |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| HTTP status | int | 200 = success |

**On success:** `context.go('/auth')`.

---

### API 7 — Get Food Menu

| Field | Value |
|---|---|
| **Feature / Page** | MenuScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/{restaurantCode}/foodmenu` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — from Secure Storage (`linkedrestaurantcode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `responseData` | List | Array of food item objects |
| `responseData[].foodId` | int | Unique food identifier |
| `responseData[].foodCode` | String | Food code |
| `responseData[].foodName` | String | Display name |
| `responseData[].foodDescription` | String | Description |
| `responseData[].cost` | num | Price |
| `responseData[].foodCategory` | String | Category (used for tab filtering) |
| `responseData[].foodImage` | String | Image URL (empty if none) |

**Loading source:** `linkedrestaurantcode` read from Secure Storage on controller init.

---

### API 8 — Smart Search

| Field | Value |
|---|---|
| **Feature / Page** | MenuScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/search/smart` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurant_code` | String | Yes | Secure Storage (`linkedrestaurantcode`) |
| `query` | String | Yes | User input (search field) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `results` or `responseData` | List | Food item objects (same shape as API 7) |

---

### API 9 — Get User Orders

| Field | Value |
|---|---|
| **Feature / Page** | OrderHistoryScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/user/{userCode}/orders` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `userCode` | String | Yes | URL path param — from Secure Storage (`usercode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `responseData` | List | Array of Order objects |
| `responseData[].createdDate` | String/DateTime | Used for sorting (newest first) |
| `responseData[].orderStatus` | String | Status for filter |
| Other order fields | Various | Parsed via `Order.fromJson()` |

---

### API 10 — Get Food Details

| Field | Value |
|---|---|
| **Feature / Page** | Food detail view (called from ApiService) |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/{restaurantCode}/fooddetails/{foodCode}` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — Secure Storage |
| `foodCode` | String | Yes | URL path param — from food item data |

**Response Model:** Unknown (Not Implemented in known screens — method exists in ApiService).

---

### API 11 — Get User Details

| Field | Value |
|---|---|
| **Feature / Page** | ProfileScreen, AdminProfileScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/user/{userCode}/details` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `userCode` | String | Yes | URL path param — Secure Storage (`usercode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| Full response | Map | Parsed via `UserProfile.fromJson()` |
| Specific fields | Unknown | Depends on `profile_model.dart` implementation |

---

### API 12 — Get Restaurant Details

| Field | Value |
|---|---|
| **Feature / Page** | ProfileScreen (restaurant detail section) |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/restaurant/{restaurantCode}/restaurantdetails` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — Secure Storage (`linkedrestaurantcode`) |

**Response Model:** Not fully determinable from available code.

---

### API 13 — Update Linked Restaurant Code

| Field | Value |
|---|---|
| **Feature / Page** | AdminRestaurantSelectScreen, RestaurantSelectScreen |
| **Method** | PUT |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/user/{userCode}/linkedrestaurantcode` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `userCode` | String | Yes | URL path param — from `state.extra` or Secure Storage |
| `restaurantCode` | String | Yes | Request body — selected from list |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| HTTP status | int | 200 or 201 = success |

**Post-response:** Updates `linkedrestaurantcode` in Secure Storage, then navigates to `/admin` or `/home`.

---

### API 14 — Get Admin Restaurant Details (Global)

| Field | Value |
|---|---|
| **Feature / Page** | AdminService (generic listing) |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/adminrestaurantdetails` |
| **Auth Required** | No |

**Request Model:** None (no path or query params).

**Response Model:** Unknown (Not fully determinable).

---

### API 15 — Get Admin Restaurants by User

| Field | Value |
|---|---|
| **Feature / Page** | AdminRestaurantSelectScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/{userCode}/adminrestaurantdetails` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `userCode` | String | Yes | URL path param — from `state.extra` |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `responseData` | List | Array of restaurant objects for selection |

---

### API 16 — Place Order

| Field | Value |
|---|---|
| **Feature / Page** | CheckoutScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/placeorder` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `userCode` | String | Yes | Secure Storage (`usercode`) |
| `restaurantCode` | String | Yes | Secure Storage (`linkedrestaurantcode`) |
| `items` | `List<Map>` | Yes | Generated from cart state (local) |
| `items[].foodCode` | String | Yes | From FoodItem model |
| `items[].quantity` | int | Yes | From cart local state |
| `items[].price` | double | Yes | From FoodItem model |
| `totalAmount` | double | Yes | Computed locally from cart items |
| `deliveryAddress` | Map | Yes | User input on checkout screen |
| `orderStatus` | String | Yes | Generated internally (e.g., "pending") |
| `deliveredDate` | String | Yes | Generated internally |
| `deliveredTime` | String | Yes | Generated internally |

**Response Model:** Unknown (Not fully determinable from available code).

---

### API 17 — Get Order Analysis (User)

| Field | Value |
|---|---|
| **Feature / Page** | HomeScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/user/order-analysis` |
| **Auth Required** | No |

**Request Model (query params):**

| Field | Type | Required | Source |
|---|---|---|---|
| `usercode` | String | Yes | Query param — Secure Storage (`usercode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| Full response | Map | Parsed via `OrderAnalysisResponse.fromJson()` |
| Specific shape | Unknown | Depends on `order_analysis_model.dart` |

---

### API 18 — Get Restaurant Order Analytics

| Field | Value |
|---|---|
| **Feature / Page** | AdminDashboardScreen, AdminAnalyticsScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/restaurant/{restaurantCode}/orderanalytics` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — Secure Storage (`linkedrestaurantcode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `statusCode` | String | "200" = success |
| `responseData` | Map | Parsed via `DashboardAnalytics.fromJson()` |
| Specific analytics fields | Various | Revenue, order counts, etc. |

---

### API 19 — Get Restaurant Orders (Admin)

| Field | Value |
|---|---|
| **Feature / Page** | AdminOrdersScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/{restaurantCode}/orders` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — Secure Storage (`linkedrestaurantcode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `statusCode` | String | "200" = success |
| `responseData` | List | Parsed via `OrderResponse.fromJson()` |

---

### API 20 — Get Restaurant Linked Users

| Field | Value |
|---|---|
| **Feature / Page** | AdminUsersScreen |
| **Method** | GET |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/Myfuture/restaurant/{restaurantCode}/linkedusers` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | URL path param — Secure Storage (`linkedrestaurantcode`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `statusCode` | String | "200" = success |
| `responseData` | List | Parsed via `UserListResponse.fromJson()` |

---

### API 21 — Admin Chat

| Field | Value |
|---|---|
| **Feature / Page** | AdminChatScreen |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/admin/chat` |
| **Auth Required** | No |

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `restaurantCode` | String | Yes | Secure Storage (`linkedrestaurantcode`), fallback `'RST001'` |
| `message` | String | Yes | User input (chat text field) |
| `chatHistory` | `List<Map<String,String>>` | Yes | Generated internally from prior messages (`[{role, content}]`) |

**Response Model:**

| Field | Type | Notes |
|---|---|---|
| `reply` | String | AI response text — parsed via `ChatResponse.fromJson()` |

---

### API 22 — User Chat

| Field | Value |
|---|---|
| **Feature / Page** | HomeScreen (user AI chat widget) |
| **Method** | POST |
| **Endpoint** | `https://myfuture-dotnet.fly.dev/api/admin/chat` |
| **Auth Required** | No |

> **Note:** Same endpoint as Admin Chat (API 21) but with additional `usercode` field.

**Request Model:**

| Field | Type | Required | Source |
|---|---|---|---|
| `usercode` | String | Yes | Secure Storage (`usercode`) |
| `restaurantCode` | String | Yes | Secure Storage (`linkedrestaurantcode`) |
| `message` | String | Yes | User input |
| `chatHistory` | `List<Map<String,String>>` | Yes | Generated internally from prior messages |

**Response Model:** Same as Admin Chat — `{ reply: String }`.

---

## 3. Complete Request Lifecycle

```
UI (Screen/Widget)
  │
  │  user action (button tap / screen init)
  ▼
Controller (Notifier)
  │  state = state.copyWith(isLoading: true)
  │  reads Secure Storage for userCode / restaurantCode
  │
  ▼
Service (AuthService or ApiService)
  │  constructs payload / URL
  │  calls Dio._dio.post/get/put(url, data: payload)
  │
  ▼
Dio HTTP Client
  │  (no interceptors)
  │  raw HTTP request to https://myfuture-dotnet.fly.dev
  │
  ▼
Backend (myfuture-dotnet on fly.dev)
  │  processes request
  │
  ▼
Dio Response
  │  response.data → dynamic (JSON decoded)
  │
  ▼
Service
  │  returns Response to caller (Repository or Controller)
  │
  ▼
Repository (auth only) or Controller (feature)
  │  inspects statusCode / status field
  │  parses into domain model (Model.fromJson)
  │
  ▼
Controller
  │  state = state.copyWith(isLoading: false, data: model)
  │  or errorMessage on failure
  │
  ▼
UI (ConsumerWidget)
  │  ref.watch(controllerProvider)
  │  rebuilds based on new state
  │  shows data / error / loading indicator
  ▼
User sees result
```

---

## 4. Repository / Service Structure

```
AuthScreen
  └─ ref.read(authControllerProvider.notifier).login(email, password)
      └─ AuthController (Notifier)
          └─ ref.read(authRepositoryProvider).login(email, password)
              └─ AuthRepository
                  └─ authService.loginUser(useremail, userpassword)
                      └─ AuthService (Dio)
                          └─ POST /api/Myfuture/login

MenuScreen
  └─ ref.read(menuControllerProvider.notifier).loadMenu()
      └─ MenuController (Notifier)
          └─ ref.read(apiServiceProvider).getFoodMenu(restaurantCode)
              └─ ApiService (Dio)
                  └─ GET /api/Myfuture/{restaurantCode}/foodmenu
```

**Auth** uses a Repository layer (Controller → Repository → Service).  
**All feature screens** call ApiService directly from the Controller (no intermediate repository for most features).

> **Exception:** `order/` feature has `order_repository.dart` (contents unknown).  
> `restaurant/` feature also has `restaurant_repository.dart` (contents unknown).

---

## 5. Interceptors

**None configured.** Both `AuthService` and `ApiService` instantiate bare `Dio()` objects:

```dart
final Dio _dio = Dio();
```

No request interceptors, response interceptors, or error interceptors are defined.

---

## 6. Error Handling

### At Service Layer
- All methods wrap Dio calls in `try/catch`
- Log error via `appLogger.e()`
- Rethrow to caller

### At Controller / Repository Layer

**Auth:**
```
DioException → read response.data for statusDescription / errordescription
Other → e.toString()
→ state = AuthFailure(errorMessage)
```

**Features:**
```
DioException → read response.data['message']
Other → e.toString()
→ state = state.copyWith(isLoading: false, errorMessage: message)
```

### At UI Layer
- Auth: `ref.listen<AuthState>` → on `AuthFailure` → `AppToast.failure(context, message)`
- Features: Watch `state.errorMessage` → display inline in UI

### Response Validation (Features)
```dart
if (response.data['statusCode'] == '200') {
  // parse model
} else {
  errorMessage = response.data['statusDescription'] ?? 'Failed';
}
```

---

## 7. Token Injection

**Not Implemented.** No Authorization headers are set. The app does not currently use JWT or session tokens.

---

## 8. Refresh Token Flow

**Not Implemented.**

---

## 9. Secure Storage Schema

When a user logs in successfully, `responseData` is saved to Secure Storage under the key `user_data`:

| Key | Type | Purpose |
|---|---|---|
| `usercode` | String | User identifier (used in API paths) |
| `username` | String | Display name |
| `useremail` | String | Email |
| `phoneNumber` | String | Contact number |
| `isrestaurentowner` | bool | Role flag |
| `linkedrestaurantcode` | String | Restaurant association (used in API paths) |
| `address` | Map | User address object |
| *(password removed)* | — | Stripped before saving |

**Storage helpers used across the app:**

| Method | Usage |
|---|---|
| `storageService.get()` | Read full user data map |
| `storageService.getUserCode()` | Shortcut for `usercode` field |
| `storageService.save(map)` | Write/overwrite user data |
| `storageService.delete()` | Clear all (logout) |
