# Royal Imports — Codebase Documentation

> Audit date: 2026-10-07 · Toolchain used for verification: Flutter 3.41.4 / Dart 3.11.1
> Scope: the Flutter client in this repository. The Laravel backend lives elsewhere and is reached over REST at `https://royalimport.nexcore.co.in`.

---

## 1. What the app is

**Royal Imports** is a B2B ordering app for an import/distribution business. Business customers (restaurants, retail shops, wholesalers) browse a catalog organised as *Main Category → Category → Sub-category (brand) → Product*, put products in a cart, and place orders. Admins manage the catalog, customers, partners, banners, contracts and orders. Drivers ("managers" in the code) see and update orders assigned to them. Orders produce PDF receipts/invoices, and customers sign a contract inside the app.

| Item | Value |
|---|---|
| Package name (pubspec) | `app` (all imports are `package:app/...`) |
| Display name | Royal Imports |
| Android applicationId | `com.royalimports.app` |
| Version | `1.0.0+1` |
| Size of `lib/` | ~22,200 lines of Dart in 152 files, of which about 2,800 lines (~13%) are commented-out code |
| Platforms scaffolded | Android, iOS, Web, Windows, macOS, Linux (only Android has Firebase config, see §8) |

---

## 2. Architecture

### 2.1 Pattern: layered, organised by layer (not by feature)

The code uses a simple three-layer design, grouped by **technical layer** rather than by feature:

```
UI (screens/, widgets/)
   │  context.read<XCubit>().method()   /   BlocConsumer / BlocBuilder
   ▼
State (cubit/)                      ← flutter_bloc Cubits, one per domain
   │  await xAPI.method()
   ▼
Data (repository/)                  ← "XxxAPI" classes calling package:http directly
   │  jsonDecode → Model.fromJson
   ▼
Models (models/)                    ← hand-written DTOs, one file per endpoint response
```

It is **not** Clean Architecture in the strict sense:

- There is no domain layer: no entities, use cases or repository interfaces. Cubits depend on concrete `XxxAPI` classes.
- Models are API response DTOs (`LoginModel`, `AddCartModel`, `DeleteCartModel` …) that go straight to the UI.
- Many screens skip the cubit and call repositories or `SessionManager` directly (e.g. `SplashScreen` calls `AuthAPI().checkStatus()`, and `CartCubit` creates `CartAPI()` itself instead of using its injected field).

The closest label is **"Bloc-flavoured MVVM organised by layer"**: Cubit ≈ ViewModel, `XxxAPI` ≈ data source.

### 2.2 State management

| Library | Status | Usage |
|---|---|---|
| **flutter_bloc (Cubit)** | Primary | 12 Cubits, all registered globally in `main.dart` with `MultiBlocProvider`. |
| `setState` | Heavy | 72 calls across 22 screens for local UI state (form fields, toggles, selected tabs). |
| hooks_riverpod / flutter_hooks | **Vestigial** | `ProviderScope` wraps the app in `main.dart`, but there are no providers and no `ref.watch`. The only hook usage is commented out. Leftover from an earlier Firebase-based version. |
| Static singletons | Present | `SessionManager` keeps `user`, `loginModel`, `userId`, `restaurantData` as mutable `static` fields. |

**How the Cubits are written.** Every Cubit follows the same pattern:

```dart
someAction(args) async {
  try {
    emit(SomethingLoading());
    final model = await api.someCall(args);
    emit(SomethingLoaded(model: model));
  } catch (e) {
    emit(SomethingError());          // the error detail is dropped
  }
}
```

- Each Cubit has one sealed-style state hierarchy (`abstract class XState`) with Loading/Loaded/Error triples for **every** operation. For example, `OrderState` has 25 state classes. Because one Cubit instance is shared by several screens, a `Loading` emitted for one operation can be picked up by another screen's listener.
- States don't implement `==` (no Equatable), so `BlocBuilder` rebuilds on every emit.
- Error states carry no message or exception.
- `AuthCubit.signUp` has its `try/catch` commented out, so a failed registration throws an unhandled exception.

| Cubit | File | Repository(ies) |
|---|---|---|
| AuthCubit | `cubit/auth/auth-cubit.dart` (+ `ath-state.dart`) | AuthAPI |
| CategoryCubit | `cubit/category/categry-cubit.dart` | CategoryAPI |
| MainCategoryCubit | `cubit/main_category.dart/categry-cubit.dart` (the folder name contains `.dart`) | MainCategoryAPI |
| BrandCubit | `cubit/brand/brand-cubit.dart` | CategoryAPI, ProductAPI |
| BannerCubit | `cubit/banner/banner-cubit.dart` | BannerAPI |
| UserCubit | `cubit/user/user-cubit.dart` | UserAPI |
| RestaurantCubit | `cubit/restaurant/restaurant-cubit.dart` | RestaurantAPI |
| PartnerCubit | `cubit/partner/partner-cubit.dart` | PartnerAPI |
| ContractCubit | `cubit/contract/contract-cubit.dart` | ContractAPI |
| OrderCubit | `cubit/order/order-cubit.dart` | OrderAPI |
| CartCubit | `cubit/cart/cart-cubit.dart` | CartAPI (also instantiates `CartAPI()` inline) |

`CartCubit` only tracks a `Map<String, bool>` saying whether each product is in the cart. It has no cart contents, totals or item count. Every add or remove also triggers a full `CartAPI().list()` call.

---

## 3. Folder structure

```
lib/
├── main.dart                 # Entry point, Firebase init, global BlocProviders, connectivity snackbar
├── constants/
│   ├── strings.dart          # APIConst: base URL + ~60 endpoint URLs + image/pdf asset paths
│   ├── enums.dart            # EmpType, Status, JobType + string converters
│   ├── image.dart            # asset path constants
│   └── size_config.dart      # static MediaQuery-derived sizing helper
├── cubit/<domain>/           # <domain>-cubit.dart + <domain>-state.dart  (12 domains)
├── repository/               # 11 *API classes using package:http
├── models/                   # 59 hand-written JSON DTOs (one per endpoint, kebab/snake mixed names)
├── screens/
│   ├── admin/                # Admin dashboard + catalog/user/order management (16 screens)
│   ├── manager/              # Driver dashboard
│   ├── super_admin/          # Legacy Firestore "app config" screens (unreachable)
│   └── *.dart                # Login, register, reset password, product list, cart/order, contract, receipts
├── styles/text_styles.dart
├── theme/                    # AppTheme.lightTheme, colour constants
├── utils/
│   ├── session_manager.dart  # SharedPreferences wrapper + static session state
│   ├── check_internet.dart   # connectivity_plus wrapper exposing a broadcast stream
│   ├── notification_utils.dart # FCM token fetch (handlers commented out)
│   ├── pdf_export_utils.dart # PDF build + Dio file download
│   ├── invoice_pdf_export.dart # Invoice PDF layout (pdf package)
│   ├── email_formattor.dart, extensions.dart
└── widgets/                  # Small reusable widgets (loading, cards, title)
test/widget_test.dart         # Default Flutter counter test; does not match this app
assets/images, assets/fonts   # Logo, login art, Nunito font family
```

**Naming problems that will slow down new contributors:**

- File names use kebab-case (`auth-cubit.dart`, `cart-add.dart`), which breaks the Dart `file_names` lint (64 analyzer hits).
- Typos: `categry-cubit.dart`, `ath-state.dart`, `resturant.dart`, `updae-product.dart`, `order_status_screeen.dart`, `manage_order_Screen.dart`.
- `lib/models/delete-category copy.dart` has a space in its name and is imported as `delete-category%20copy.dart`.
- The folder `cubit/main_category.dart/` is named like a Dart file.
- Both `screens/view_products_screen.dart` and `screens/admin/view_products_screen.dart` exist, with different classes.

---

## 4. Entry points and app bootstrap

`lib/main.dart`

1. `WidgetsFlutterBinding.ensureInitialized()`
2. `Firebase.initializeApp()` with no `options:`, then `setupFirebaseMessanging()`. Both run in a `try/catch` that only `debugPrint`s, so on platforms without native Firebase config (iOS, Web, desktop) startup continues with Firebase off and no warning.
3. `runApp(ProviderScope(child: MyApp()))`.
4. `MyApp` creates a `ConnectivityService` and builds a `MultiBlocProvider` with all 11 Cubits.
5. `MaterialApp(home: SplashScreen(), builder: …)`. The `builder` wraps every route in a `StreamBuilder<List<ConnectivityResult>>` that shows or hides a "No Internet Connection" `SnackBar`.
6. `SystemChrome.setPreferredOrientations` (portrait only) is called inside `build()` on every rebuild.

`SplashScreen` → `AuthAPI().checkStatus()`:
- `status == true` → reads the saved `LoginModel` and routes by `data.type` (see §5).
- any exception → `LoginScreen`.
- **`status == false` → no branch handles it, so the user stays on the splash screen** (see the Production Readiness Plan, P0).

---

## 5. Navigation and routing

- **Imperative `Navigator` 1.0 only.** There are 52 `Navigator.push*` calls with inline `MaterialPageRoute(builder: …)`. There are no named routes, no route table, no deep links and no `go_router`.
- Routing by role is duplicated in `SplashScreen` and `LoginScreen`:

| `data.type` (lowercased) | Destination |
|---|---|
| `admin` | `AdminDashboard` (`screens/admin/admin_home_screen.dart`) |
| `retail shop`, `restaurant`, `wholesaler` | `ProductsListScreen` (`screens/view_products_screen.dart`) |
| `driver` | `ManagerDashboard` (`screens/manager/manager_home_screen.dart`) |
| anything else | `throw Exception('Unknown employee type')` inside a route builder, which shows a red error screen |

- `RestaurantDrawer` (`screens/drawer_menu.dart`) is the main side menu for customer roles.
- **Unreachable screens** (no references anywhere): `ViewCategoryPage`, `ViewProductPage` (admin), `BlankScreen`, `ImporterDashboard`, `AppConfigScreen`. These are also the only live Firestore users besides the unused `ProductCardWithRef` widget.
- `EmpType` in `enums.dart` (`admin, importer, driver, restaurant, retailShop, wholesaler`) doesn't match the backend's role strings (`'retail shop'`), and the router doesn't use it.

---

## 6. Network / API layer

**Client:** `package:http` (v1.6) everywhere in `repository/`, plus `Dio` only for file downloads in `utils/pdf_export_utils.dart`.

**Endpoints:** all are defined as `static String` fields on `APIConst` in `lib/constants/strings.dart`, built from one hard-coded `baseUrl`. The commented-out alternative is a LAN dev server (`http://192.168.1.206:8000`). There are no flavours or environment switching. Laravel conventions show through: the `_` prefix on resource routes, `?_method=PUT` method spoofing for multipart updates, and `/api/password/*` for reset.

**Typical repository call:**

```dart
Future<OrderListModel> list() async {
  String? token = await SessionManager().getAPIToken();
  return http.get(uri, headers: {
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  }).then((r) {
    log(r.body);
    return OrderListModel.fromJson(jsonDecode(r.body));
  });
}
```

What this means:

- **No HTTP status handling.** Only one `statusCode` check exists in the codebase. A 401, 422 or 500 response is parsed as if it were a success model. Laravel HTML error pages make `jsonDecode` throw, and that becomes a message-less `XxxError` state.
- **No timeouts** on `http` calls (one `.timeout(` exists in the codebase). There are no retries and no cancellation.
- **No shared client or interceptor.** Each method builds its own headers and reads the token from SharedPreferences on every call. If the token is null, the header becomes the literal string `Bearer null`.
- **Response bodies are logged** with `dart:developer` `log()` (207 call sites). These include login responses, which contain the bearer token.
- **Multipart uploads** set `Content-Type: multipart/form-data` by hand, which overrides the boundary the `http` package generates. They also use `dart:io File`, so uploads cannot work on Web.
- `package:path` is imported in 4 repositories but isn't declared in `pubspec.yaml` (it is only available as a transitive dependency).
- **No pagination.** All list endpoints return the full collection.

**Models:** hand-written `fromJson`/`toJson` with every field nullable. There's no code generation (`json_serializable`/`freezed`), no equality, and they're mutable. A field with the wrong type (e.g. `id` sent as a string) throws a `TypeError` at runtime.

---

## 7. Local storage and session

`lib/utils/session_manager.dart`, a singleton wrapping **SharedPreferences** (plain-text storage on every platform):

| Key | Contents |
|---|---|
| `savedUser` | Full `LoginModel` JSON, **including the bearer token** |
| `token` | Bearer token (stored a second time) |
| `remmberuser` | `{email, password}` **stored as plain text** when "Remember me" is ticked |
| `notification` | FCM device token |
| `<the user's id value>` | `setUserId` uses the *value* of the static `userId` field as the key. The first write uses key `""` and later writes use the previous id, so `getUserId()` is unreliable. |

Other details:

- The static `SessionManager.user` field is never assigned, so `selectedEmpType` always falls back to `EmpType.importer`.
- `getUser()` force-unwraps (`!`) and throws if no user is saved.
- `signOut` and `saveUser(null)` call `prefs.clear()` and then restore only "remember me", so the FCM token is wiped as well.
- Writes after login (`saveUser`, `setUserId`, `setAPIToken`) are not awaited before navigating to the next screen.

No database, no offline cache and no secure storage are used.

---

## 8. Firebase usage

| Product | Real usage |
|---|---|
| firebase_core | Initialised at startup. Only Android has `google-services.json`. There is no `firebase_options.dart`, no iOS `GoogleService-Info.plist` and no web config. |
| firebase_messaging | `getToken()` only. The token is saved locally but **never sent to the backend**. The `device_token` sent to `/api/_checkLoginStatus` is actually the API bearer token. There are no foreground, background or tap handlers. |
| cloud_firestore | Only in unreachable legacy screens and the unused `ProductCardWithRef`. Android also hard-codes `com.google.firebase:firebase-firestore:23.0.3` in Gradle. |
| firebase_storage | One unused method (`_uploadInvoiceToFirebase`) plus code that is commented out. |
| firebase_auth | Imported once; not used. |

In short, the app has moved from Firebase to Laravel, but the Firebase dependencies and dead code are still in the project.

---

## 9. Key features → where they live

| Feature | Screens | Cubit / API |
|---|---|---|
| Login / register / forgot and reset password (OTP) | `login_screen`, `register_screen`, `reset_password_screen` (`ForgetPasswordScreen`), `reset_password` | AuthCubit / AuthAPI |
| Session check and role routing | `splash_screen` | AuthAPI.checkStatus |
| Product catalog (main category → category → brand → product tabs) | `view_products_screen` (1,238 lines) | MainCategoryCubit, CategoryCubit, BrandCubit |
| Cart (add/remove per product, quantities) | `view_products_screen`, `add_update_order_screen` | CartCubit / CartAPI, OrderAPI.addRemove |
| Place / update / cancel orders, order status | `add_update_order_screen`, `update_order_screen`, `order_status_screeen`, `order_details_screen` | OrderCubit / OrderAPI |
| Receipts and invoices (PDF build, view, download, share) | `order_details_screen`, `view_receipt_page` | `utils/invoice_pdf_export.dart`, `pdf_export_utils.dart`, pdf, printing, pdfx, open_filex |
| Contract signing (signature pad → PDF upload) | `contract_sign_screen`, `admin/contract_screen` | ContractCubit / ContractAPI |
| Restaurant / customer profile | `add_resturant_details_screen`, `view_resturant_page`, `home_screen` | RestaurantCubit |
| Admin: catalog management | `admin/add_category_type`, `manage_sub_category` (1,598 lines), `manage_product`, `add_products_screen` | Category / Brand / MainCategory cubits |
| Admin: users and drivers | `admin/add_manager_screen`, `manage_managers` | UserCubit |
| Admin: partners, banners | `add_partner_details_screen`, `admin/add_sliders_screen`, `view_sliders_screen` | PartnerCubit, BannerCubit |
| Admin: orders | `admin/manage_order_Screen`, `confirm_orders` | OrderCubit |
| Driver: assigned orders | `manager/manager_home_screen` | OrderCubit.empOrderList |
| Connectivity banner | `main.dart` builder | `utils/check_internet.dart` |

---

## 10. Theming and UI

- A single `AppTheme.lightTheme` (Material 3 defaults from Flutter 3.41) with the Nunito font. There is no dark theme.
- Colours are global constants in `theme/theme_colors.dart` (`kPrimaryColor`, `black`, `white`).
- `SizeConfig` keeps static screen sizes captured once in `SplashScreen`, so they don't update on rotation, resize or web window changes.
- Feedback is shown with a mix of `fluttertoast` (69 call sites) and `SnackBar`.
- No localisation. All strings are hard-coded in English.

---

## 11. Build and tooling snapshot

- `flutter analyze`: **330 issues, 0 errors** (see `Required_Updates.md`).
- Tests: one default counter `widget_test.dart` that refers to UI this app doesn't have. It would fail.
- Android Gradle uses the imperative `apply from: flutter.gradle`, which **Flutter 3.41 refuses to build** (see `Production_Readiness_Plan.md`).
- No CI, no flavours, no `.env`. The README is the default Flutter template.
