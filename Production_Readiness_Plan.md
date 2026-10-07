# Royal Imports — Production Readiness Plan

> Audit date: 2026-10-07 · Flutter 3.41.4 / Dart 3.11.1
> Companion docs: `Codebase_Documentation.md` (how the app works) and `Required_Updates.md` (dependency and API changes).

## Overall verdict: **not production-ready**

| Dimension | Score | Headline |
|---|---|---|
| Builds on current toolchain | 0/10 | Android Gradle setup is rejected by Flutter 3.41. iOS has no Podfile, no Firebase plist and a deployment target that's too low. |
| Security | 2/10 | Password stored in plain text, tokens in SharedPreferences, bearer tokens logged, Android backups on. |
| Error handling and observability | 2/10 | No HTTP status checks, no timeouts, errors dropped, no crash reporting, no global error handlers. |
| Environment config | 1/10 | One hard-coded production URL, no flavours, release builds signed with the debug key. |
| Correctness | 4/10 | Splash dead-end, broken `setUserId` key, 37 unsafe `BuildContext` uses, FCM token never registered with the backend. |
| UI / performance | 5/10 | Works on phones. Large monolithic screens, no image caching, no pagination, static sizing. |
| Tests | 0/10 | One default template test, which fails for this app. |

---

## 1. Security and environments

### 1.1 Secrets and hard-coded configuration

| Finding | Location | Risk |
|---|---|---|
| Production base URL hard-coded; dev URL left in a comment | `lib/constants/strings.dart:2-3` | Developers and testers hit production data. A staging build needs a code edit. |
| No flavours, `--dart-define` or `.env` | — | Same as above. Push notifications and Firebase project are shared between environments. |
| `google-services.json` committed (contains a Firebase Android API key) | `android/app/google-services.json` | This is normal for Firebase, but the key **must be restricted** in Google Cloud Console to package `com.royalimports.app` + SHA-256, and Firestore/Storage security rules must be locked down because the legacy collections still exist. |
| No other hard-coded API secrets found | grep for `api_key`, `secret`, `AIza…`, literal passwords in `lib/`, `web/`, platform sources | ✅ |
| Release build signed with **debug keystore** | `android/app/build.gradle` → `signingConfig signingConfigs.debug` | Play Store will reject the upload, and anyone with the debug key can sign "updates". |

### 1.2 Credential and token handling

| Finding | Location | Fix |
|---|---|---|
| **"Remember me" stores the raw password** in SharedPreferences | `login_screen.dart:46-50`, `SessionManager.setRemmberUser` | Store only the email. Rely on a long-lived session token or platform autofill / credential manager. Delete the existing `remmberuser` value on upgrade. |
| Bearer token stored twice in plain text (`token` key and inside `savedUser` JSON) | `SessionManager` | `flutter_secure_storage` (Keychain / Android Keystore) for the token. Keep non-sensitive profile data in prefs, without the token. |
| Tokens and full API responses written to logs | 207 `log()` calls. `AuthAPI.login` logs the response body, which contains the token. | Central logger that is silent in release builds and redacts `Authorization` / `token` fields. |
| `android:allowBackup` not set (defaults to `true`) | `AndroidManifest.xml` | Android backups copy SharedPreferences, including the token and password, to the user's Google Drive. Set `android:allowBackup="false"` or add `dataExtractionRules` that exclude prefs. |
| `Authorization: Bearer null` sent when there's no token | every repository | Central client that leaves out the header when there's no token and turns a 401 into a forced logout. |
| No token expiry or refresh handling; 401 is not detected | — | Interceptor: on 401, clear the session and route to login. |
| `device_token` sent to `/_checkLoginStatus` is the API token, not the FCM token | `AuthAPI.checkStatus` | Send the FCM token from `getNotificationToken()`, and register it after login or when `onTokenRefresh` fires. |
| `signOut()` calls `prefs.clear()` | `SessionManager` | Delete specific keys only. Call the backend `/_userlogout` so the Sanctum token is revoked. |
| No certificate pinning | — | Optional (P2) for a B2B app. HTTPS is in place. |
| pdf.js loaded from jsDelivr without SRI | `web/index.html` | Self-host it or add `integrity=` hashes. |

### 1.3 Server-side assumptions to verify with the Laravel team

The client doesn't enforce authorisation; it only hides admin screens based on `data.type`. Confirm that every `/_*` endpoint checks the **role server-side**. Also confirm there's rate limiting on `/api/login` and `/api/password/*`, which take OTP codes and can be brute-forced.

---

## 2. Error handling, crash reporting and logging

| Area | Current | Target |
|---|---|---|
| HTTP status codes | Ignored. A 4xx/5xx body is parsed as a success model. | One `ApiClient` (Dio) that maps status codes to typed failures (`Unauthorized`, `Validation(errors)`, `Server`, `Network`, `Timeout`). |
| Timeouts | None | `connectTimeout` 10 s, `receiveTimeout` 30 s, longer for uploads. |
| Retries | None | Retry idempotent GETs with backoff on network errors. |
| JSON parsing | `jsonDecode` + hand-written `fromJson` with `!` | Wrap parsing errors in a typed failure. Move to `json_serializable` so types are checked. |
| Cubit errors | `catch (e) { emit(XError()); }`, so the message is lost | `emit(XError(failure.userMessage))`, and log `e` + stack trace to Crashlytics. |
| Missing try/catch | `AuthCubit.signUp` (commented out), `CartCubit.checkProductInCart`, `SplashScreen` `status == false` path | Add handling. |
| Firebase init failure | Swallowed with `debugPrint` | Log it, and keep Firebase disabled only on platforms where it's intentionally unsupported. |
| Global error hooks | **None** (no `FlutterError.onError`, `PlatformDispatcher.instance.onError` or `runZonedGuarded`) | Wire all three to Crashlytics or Sentry. |
| Crash reporting | **None** | `firebase_crashlytics` (Firebase is already a dependency). Use Sentry if web/desktop are real targets. |
| Logging | `print` ×21, `log` ×207, `debugPrint` ×4 | `package:logging` or `logger` with levels. Off in release builds. Send breadcrumbs to the crash reporter. |
| User feedback | Mix of Fluttertoast and SnackBar. Many errors show nothing. | One `showError(context, failure)` helper based on SnackBar. |
| Unknown role | `throw Exception('Unknown employee type')` inside a route builder (red error screen) | Route to an "account not configured" screen and log out. |

---

## 3. Platform configuration

### 3.1 Android

| Item | Current | Required |
|---|---|---|
| Flutter Gradle plugin apply | Imperative `apply from: flutter.gradle`. **The build fails on Flutter 3.41** (the SDK script now throws a `GradleException`). | Declarative `plugins {}` block (see `Required_Updates.md` §5) |
| AGP / Gradle / Kotlin | 7.2.0 / 7.5 / 1.7.10 | 8.11.1 / 8.14 / 2.2.20 (Flutter 3.41 template defaults) |
| compileSdk | 34 (hard-coded) | `flutter.compileSdkVersion` → 36 |
| targetSdk | `flutter.targetSdkVersion` → 36 | ✅ (Play requires ≥ 35 for new apps and updates) |
| minSdk | 21 | 23+ (FlutterFire), or `flutter.minSdkVersion` = 24 |
| namespace | missing (manifest `package=`) | `namespace "com.royalimports.app"` (AGP 8 requirement) |
| Java target | 1.8 | 17 |
| Release signing | debug key | Upload keystore through `key.properties` (gitignored). Enroll in Play App Signing. |
| Code shrinking / obfuscation | Not configured | `minifyEnabled true`, `shrinkResources true`, and `flutter build appbundle --obfuscate --split-debug-info=build/symbols`. Upload symbols to Crashlytics. |
| Permissions declared | `INTERNET` only | Add **`POST_NOTIFICATIONS`** (Android 13+). FCM notifications are silently blocked without it, and the app must request it at runtime. No storage permission is needed if downloads use the app directory or MediaStore (see below). |
| Hard-coded download path | `pdf_export_utils.dart` writes to `/storage/emulated/0/Download/...` | Fails on Android 10+ under scoped storage, and the failure is hidden by a catch. Use `printing`'s share sheet, `share_plus`, or a MediaStore-based saver. |
| `<queries>` | `tel`, `mailto` | Add an `https` VIEW intent if `url_launcher` opens web URLs. |
| `allowBackup` | default true | `false`, or exclusion rules (§1.2) |
| Stale manual deps | `multidex:1.0.3`, `firebase-firestore:23.0.3` | Remove |

### 3.2 iOS

| Item | Current | Required |
|---|---|---|
| Deployment target | 11.0 | 15.0 (FlutterFire minimum) |
| Podfile | Missing (iOS has never been built with these plugins) | Generate it, set `platform :ios, '15.0'` |
| Firebase | No `GoogleService-Info.plist`. Init fails silently on iOS. | `flutterfire configure`, then add the APNs key in the Firebase console and enable the Push Notifications + Background Modes (remote-notification) capabilities. |
| Info.plist usage strings | **None** | `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` (`image_picker`). **Without these the app crashes** when the user picks an image. |
| Bundle ID / signing | Not checked in. Verify it in Xcode. | Match the Android ID convention. Set up App Store Connect. |
| Privacy manifest | Not present | `PrivacyInfo.xcprivacy` (required by Apple since 2024). Declare UserDefaults use (SharedPreferences). |

### 3.3 Web / desktop

The repo scaffolds Web, Windows, macOS and Linux, but none of them can work as-is: there's no Firebase config, `dart:io File` is used for uploads and PDFs, and Fluttertoast is mobile-centric. **Decision needed:** either declare them unsupported and remove the folders (smaller maintenance burden), or make it a P2 project to abstract file I/O (`XFile` + bytes) and add `firebase_options.dart`.

---

## 4. Functional bugs found during the audit

| # | Bug | Location | Impact |
|---|---|---|---|
| B1 | `checkStatus()` returning `status: false` (expired or revoked token) has no branch, so **the user stays on the splash screen** | `splash_screen.dart:29-70` | Returning users with an expired session can't reach the login screen without reinstalling or clearing app data. |
| B2 | `setUserId` / `getUserId` use the **value** of `userId` as the prefs key | `session_manager.dart:101-109` | The stored user id can't be read back reliably. |
| B3 | `SessionManager.user` is never assigned, so `selectedEmpType` is always `importer` | `session_manager.dart:33` | Any logic that depends on `selectedEmpType` is wrong. |
| B4 | Session writes are not awaited before navigation | `login_screen.dart:189-194` | The first API call after login can read a null token and send `Bearer null`. |
| B5 | Multipart requests override `Content-Type` and drop the boundary | Product/Order/Banner/Partner/Restaurant/Contract APIs | Uploads may fail depending on the server parser. Test receipt and contract upload end-to-end. |
| B6 | Product image upload code is commented out | `ProductAPI.add/update` | Admins pick an image that is never sent. |
| B7 | `AuthCubit.signUp` has no error handling | `auth-cubit.dart:13-21` | The registration loading dialog never closes on network or server error. |
| B8 | FCM token never sent to the backend, and no message handlers | `notification_utils.dart` | Push notifications can't target users. Foreground messages are dropped. |
| B9 | A single shared `OrderCubit` / `CartCubit` serves several screens at once | `main.dart` | A `Loading` state on one screen can trigger listeners (dialogs, pops) on another. Cart state is per-product booleans only. |
| B10 | 37 `use_build_context_synchronously` cases | see `Required_Updates.md` §4.2 | Intermittent crashes after async calls when the user navigates away. |
| B11 | Fixed-path Android download fails on Android 10+ | `pdf_export_utils.dart:161` | "Failed to Download" on most devices. The temp file path is returned instead. |
| B12 | Connectivity snackbar is driven by `StreamBuilder` in `MaterialApp.builder` with `addPostFrameCallback` on every rebuild | `main.dart` | Duplicate snackbars. `ConnectivityResult` doesn't mean the internet is actually reachable. |

---

## 5. UI responsiveness and performance

| Finding | Evidence | Recommendation |
|---|---|---|
| Monolithic screens | `manage_sub_category.dart` 1,598 lines, `view_products_screen.dart` 1,238, `order_details_screen.dart` 671 | Split into widgets per section. This makes rebuilds smaller and the screens testable. |
| Rebuilds on every emit | States have no equality. Large `BlocBuilder`s with no `buildWhen`. | `Equatable` / records, `buildWhen`, `BlocSelector`. |
| Cart check does a full `CartAPI().list()` for **every** product add/remove/check | `CartCubit.checkProductInCart` | Load the cart once into a `CartState(items, total, count)` and update it locally. |
| No pagination | All list endpoints return the whole collection | Add `?page=` (Laravel `paginate()`) + infinite scroll for products, orders and users. |
| No image caching | 17 `Image.network` calls with no `cacheWidth` and few `errorBuilder`s | `cached_network_image` with placeholder/error widgets, and `memCacheWidth` for thumbnails. |
| PDF generation on the UI isolate | `invoice_pdf_export.dart` (752 lines) | Build the PDF bytes in `Isolate.run` / `compute`. Show progress. |
| Static `SizeConfig` captured once in splash | `constants/size_config.dart` | `MediaQuery.sizeOf`, `LayoutBuilder`. This matters for tablets, split-screen and web. |
| Portrait-only orientation set inside `build()` | `main.dart` | Move it to `main()`. Reconsider for tablets. |
| Text scaling / accessibility not checked | No `Semantics`, fixed heights in cards | Test at 200% text scale and with TalkBack/VoiceOver. Avoid fixed-height text containers. |
| 2,800 lines of commented-out code (~13% of `lib/`) | across `lib/` | Delete it. This doesn't change runtime performance, but it slows down reading and maintenance. |
| Unused native SDKs (Firestore, Storage, Auth) | `pubspec.yaml` | Removing them cuts APK/IPA size and cold-start time. |

---

## 6. Test coverage

| Type | Current | Target for v1.0 |
|---|---|---|
| Unit (repositories, models, SessionManager) | 0 | Model `fromJson` round-trips from real API fixtures. `ApiClient` error mapping. Session save/restore/clear. |
| Cubit (`bloc_test` + `mocktail`) | 0 | Every Cubit: success, error, and loading order. Auth, Cart and Order first. |
| Widget | 1 (template counter test, **fails**) | Login form validation, splash routing per role, cart toggle, order summary. |
| Integration (`integration_test`) | 0 | Login → browse → add to cart → place order → view receipt, against a staging backend. |
| Golden | 0 | Optional: invoice PDF layout, key screens. |
| CI | None | GitHub Actions: `flutter analyze --fatal-warnings`, `flutter test --coverage`, `flutter build appbundle`/`ipa` on each PR. Coverage gate at 40%, rising over time. |

Testability blockers to fix first: repositories are created inline (`CartAPI()`, `AuthAPI()`), `SessionManager` is a static singleton, and `http` is called through top-level functions. Inject an `ApiClient` and a `SessionStore` interface so they can be mocked.

---

## 7. Prioritised roadmap

### P0: Blockers (must be done before any production release)

**Build and ship**
- [ ] Migrate Android to the declarative Flutter Gradle plugin. Upgrade to AGP 8.11 / Gradle 8.14 / Kotlin 2.2, add `namespace`, Java 17, compileSdk from Flutter.
- [ ] Remove `multidex:1.0.3` and `firebase-firestore:23.0.3` from `android/app/build.gradle`.
- [ ] Set up a release keystore with `key.properties` (gitignored). Stop signing release builds with the debug key.
- [ ] Fix the `pubspec.yaml` SDK constraint (`^3.10.0`) and pin every unconstrained dependency.
- [ ] iOS (if it's a launch target): deployment target 15, generate the Podfile, add `GoogleService-Info.plist`, **add the photo/camera usage strings**, add a privacy manifest.

**Security**
- [ ] Stop storing the password for "Remember me". Migrate and delete existing `remmberuser` values.
- [ ] Move the bearer token to `flutter_secure_storage`, and remove it from the `savedUser` JSON.
- [ ] Remove or redact response and token logging. Make logging silent in release builds.
- [ ] Set `android:allowBackup="false"` or add backup exclusion rules.
- [ ] Restrict the Firebase API key in Google Cloud and lock down the Firestore/Storage rules for the legacy collections.
- [ ] Confirm server-side role checks and login/OTP rate limiting with the backend team.

**Correctness**
- [ ] Splash: handle `status == false` and any non-success by clearing the session and routing to Login (B1).
- [ ] Fix `setUserId`/`getUserId` key (B2) and await session writes before navigating (B4).
- [ ] Add a single `ApiClient`: status-code mapping, timeouts, JSON error handling, a 401 → logout interceptor, and no `Bearer null`.
- [ ] Restore error handling in `AuthCubit.signUp`. Carry error messages in every `XError` state and show them in the UI.
- [ ] Replace `throw Exception('Unknown employee type')` with a safe fallback screen.
- [ ] Fix the 37 `use_build_context_synchronously` cases (check `mounted` after `await`).

**Observability**
- [ ] Add Firebase Crashlytics with `FlutterError.onError` + `PlatformDispatcher.instance.onError`, and upload obfuscation symbols.

**Environments**
- [ ] Add `dev` / `staging` / `prod` flavours (or `--dart-define-from-file=env/<flavor>.json`) for base URL, app name suffix, and Firebase project.

### P1: High priority (first release cycle after launch, or before launch if time allows)

- [ ] Push notifications end to end: request permission (`POST_NOTIFICATIONS`, iOS), send the FCM token to the backend after login and on `onTokenRefresh`, and add foreground/background/tap handlers with deep-link to the order.
- [ ] Rewrite the cart: `CartState` holds items, quantities, totals and count. Load it once and update it optimistically. Show a badge in the app bar.
- [ ] Fix multipart uploads (drop the manual `Content-Type`). Restore the product image upload (B5, B6).
- [ ] Fix PDF download on Android 10+ (share sheet or MediaStore). Generate PDFs off the UI isolate.
- [ ] Remove dead dependencies and code: `cloud_firestore`, `firebase_auth`, `firebase_storage`, `hooks_riverpod`, `flutter_hooks`, `expandable_page_view`, `cupertino_icons`, unreachable screens, 2,800 lines of commented-out code.
- [ ] `flutter pub upgrade`, upgrade `flutter_bloc` to 9, `dart fix --apply` for the 52 deprecated-API uses (`withOpacity`, `MaterialStateProperty`, `WillPopScope`, `DropdownButtonFormField.value`, `AppBarTheme.color`).
- [ ] Testing foundation: dependency injection for repositories and session, `bloc_test` for Auth/Cart/Order, model fixture tests, a fixed `widget_test.dart`. CI running analyze + test + build.
- [ ] Pagination for product, order and user lists, with pull-to-refresh on every list.
- [ ] `cached_network_image` for all product, banner and restaurant images.
- [ ] Use one feedback mechanism (SnackBar) and replace Fluttertoast.
- [ ] Replace the default README with setup, flavour, build and release instructions.

### P2: Enhancements

- [ ] Move to a feature-first structure (`features/<auth|catalog|cart|orders|admin>/{data,domain,presentation}`) with repository interfaces.
- [ ] `go_router` with an auth/role redirect guard. Remove the duplicated role switch.
- [ ] `json_serializable`/`freezed` models, and Dart 3 `sealed` state classes with exhaustive `switch`.
- [ ] Rename files to snake_case and fix typos (`categry`, `ath-state`, `resturant`, `updae`, `delete-category copy.dart`, `main_category.dart/` folder).
- [ ] Responsive layouts for tablet and web (`LayoutBuilder` breakpoints). Remove `SizeConfig`.
- [ ] Decide on web/desktop support: either remove the platform folders or abstract file I/O and add `firebase_options.dart`.
- [ ] Offline cache for catalog data. Real internet-reachability check instead of plain connectivity.
- [ ] Localisation (`flutter_localizations` + ARB), dark theme, accessibility pass (semantics, 200% text scale).
- [ ] Certificate pinning, root/jailbreak detection (optional for B2B).
- [ ] Integration tests against staging in CI. Golden tests for the invoice PDF.
- [ ] Performance monitoring (Firebase Performance or Sentry tracing) and analytics on key funnels (login → order).

---

## 8. Definition of done for v1.0 release

- `flutter build appbundle --release --flavor prod` and `flutter build ipa --flavor prod` succeed in CI.
- `flutter analyze` reports 0 errors and 0 warnings. Infos are tracked in a backlog.
- No credentials or tokens in SharedPreferences or logs (verified on a release build with `adb logcat` and a prefs dump).
- Crashlytics receives a test crash from a release build, with symbols.
- Cubit and model unit tests pass, with coverage ≥ 40% on `cubit/` and `repository/`.
- Manual QA on Android 10, 13 and 15 and iOS 16+: login, expired session, role routing, cart, order, receipt download, contract signing, push notification.
