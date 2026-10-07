# Royal Imports: Production Readiness Backlog (iPhone launch)

## Context

The audit in `Production_Readiness_Plan.md` / `Required_Updates.md` found that the app can't be shipped. The problems:
- It doesn't build on Flutter 3.41.
- iOS has never been configured: no Podfile, no Firebase plist, deployment target 11, no usage strings, ATS disabled, display name "App".
- Credentials are stored in plain text.
- Networking has no error handling.
- There's no crash reporting and there are no tests.

**Goal:** ship v1.0 to the **App Store (iPhone)** while keeping **Android building**, **without changing the Laravel backend**. iOS builds run on **Codemagic** because development happens on Windows.

**Story conventions**
- Sizes: **XS** ≤ 2 h · **S** ≤ ½ day · **M** ≤ 1 day. Anything bigger has been split.
- Each story has a single outcome and an acceptance check (AC). `→` marks dependencies.
- One PR per story. The PR passes `flutter analyze` with no new warnings, and CI is green once E4 exists.

**Constraints that come from "no backend changes"**
- Pagination and server-side rate limiting are **out of scope**. They're recorded as risks.
- FCM registration reuses the existing `device_token` field on `POST /api/_checkLoginStatus` (`AuthAPI.checkStatus`, `lib/repository/auth.dart`).
- In-app account deletion (App Store guideline 5.1.1(v)) uses the existing `DELETE /api/_users/{id}` if it accepts the user's own token. If not, self-registration is removed (see E16).

---

## Milestones

| Milestone | Epics | Exit criteria | Est. |
|---|---|---|---|
| **M1: It builds** | E0–E4 | Codemagic produces a signed TestFlight build. The Android debug APK builds. | ~1.5 wk |
| **M2: It's safe** | E5–E9 | No secrets in prefs or logs, typed API errors, Crashlytics live, session bugs fixed | ~2 wk |
| **M3: It works on iPhone** | E10–E13 | Push, cart, PDFs, uploads and UI verified on a physical iPhone through TestFlight | ~2 wk |
| **M4: It's shippable** | E14–E17 | Tests in CI, App Store compliance done, release submitted | ~1.5–2 wk |

---

## E0 · Accounts and decisions (PM-owned)

- **E0-1 (XS)** Confirm an Apple Developer Program membership (organisation) exists, and add the dev as Admin/App Manager. *AC:* the dev can sign in to App Store Connect.
- **E0-2 (XS)** Register the bundle ID `com.royalimports.app` in the Apple Developer portal with the Push Notifications capability. *AC:* the ID is listed with Push enabled.
- **E0-3 (XS)** Create the App Store Connect app record (name "Royal Imports", primary language, SKU). *AC:* the app record exists.
- **E0-4 (XS)** Create an App Store Connect API key (App Manager role) for Codemagic. *AC:* the `.p8` file, key ID and issuer ID are stored in the password manager.
- **E0-5 (XS)** Create an APNs auth key (`.p8`). *AC:* key and key ID are stored.
- **E0-6 (XS)** Confirm Firebase project access (the project behind `android/app/google-services.json`). *AC:* the dev is Owner/Editor.
- **E0-7 (XS)** Create Codemagic team and app linked to the git repo. *AC:* Codemagic sees the repo.
- **E0-8 (XS)** Get a **staging** base URL from the backend owner, or confirm only prod exists. *AC:* the URL(s) are documented.
- **E0-9 (XS)** Get **test accounts** for each role (admin, restaurant, retail shop, wholesaler, driver), plus one for App Review. *AC:* credentials are in the password manager.
- **E0-10 (S)** **Spike:** with a test user's own token, call `DELETE /api/_users/{ownId}` against staging/prod using curl. *AC:* the result is documented. It decides between E16-3a and E16-3b.
- **E0-11 (XS)** **Spike:** confirm with the backend owner that `device_token` on `_checkLoginStatus` is stored and used to send FCM pushes. *AC:* the answer is documented. It decides how E10 is done.
- **E0-12 (XS)** Decide whether iPad is supported. Recommendation: **iPhone only** (no iPad screenshots or layout QA). *AC:* the decision is recorded.

## E1 · Dependency and project hygiene

- **E1-1 (XS)** In `pubspec.yaml`, change `environment.sdk` to `^3.10.0` and add `flutter: ">=3.38.0"`. *AC:* `flutter pub get` succeeds. Note any new analyzer findings.
- **E1-2 (XS)** Pin the 7 unconstrained deps (`firebase_messaging`, `pdf`, `printing`, `dio`, `path_provider`, `flutter_bloc`, `hooks_riverpod`) to their current `^` versions. *AC:* the lockfile is unchanged.
- **E1-3 (XS)** Add `path` as a direct dependency. *AC:* the 4 `depend_on_referenced_packages` infos are gone.
- **E1-4 (XS)** Remove `ProviderScope`, `hooks_riverpod` and `flutter_hooks` (`lib/main.dart`). *AC:* the app starts.
- **E1-5 (S)** Delete the unreachable Firestore screens: `screens/admin/view_categories_screen.dart`, `screens/admin/view_products_screen.dart`, `screens/super_admin/*`, `screens/blank_screen.dart`, `screens/importer-dashboard.dart`. *AC:* analyze is clean and every route still opens.
- **E1-6 (XS)** Delete `ProductCardWithRef` (`screens/view_products_screen.dart:1117+`) and the Firestore refs in `models/product.dart`. *AC:* no `cloud_firestore` imports remain.
- **E1-7 (XS)** Delete `_uploadInvoiceToFirebase` (`order_details_screen.dart:587`). *AC:* no `firebase_storage` imports remain.
- **E1-8 (XS)** Remove `cloud_firestore`, `firebase_storage`, `firebase_auth`, `expandable_page_view` and `cupertino_icons` from the pubspec. *AC:* `pub get` and analyze are clean.
- **E1-9 (S)** `flutter pub upgrade` (minor and patch only). *AC:* the app builds and login works.
- **E1-10 (XS)** Remove the `web/`, `windows/`, `macos/` and `linux/` folders (out of scope) and the pdf.js CDN script. *AC:* `flutter build ios --no-codesign` is unaffected.
- **E1-11 (XS)** Delete `test/widget_test.dart` (the template test fails). It's replaced in E15. *AC:* `flutter test` passes.

## E2 · iOS project configuration

All of these are text edits to `ios/` files, so they can be done on Windows and verified by the Codemagic build.

- **E2-1 (XS)** Set `IPHONEOS_DEPLOYMENT_TARGET = 15.0` in all 3 configurations in `ios/Runner.xcodeproj/project.pbxproj`. *AC:* grep shows 15.0 ×3.
- **E2-2 (XS)** Add `ios/Podfile` from the current Flutter template with `platform :ios, '15.0'`. *AC:* `pod install` succeeds on Codemagic.
- **E2-3 (XS)** Set `TARGETED_DEVICE_FAMILY = 1` (iPhone only, per E0-12). *AC:* the build is iPhone-only.
- **E2-4 (XS)** Set `CFBundleDisplayName` to **Royal Imports** and `CFBundleName` to `RoyalImports` (`ios/Runner/Info.plist`). *AC:* the home screen label is correct.
- **E2-5 (XS)** Remove `NSAllowsArbitraryLoads` (ATS). The API is HTTPS. *AC:* API calls work on device.
- **E2-6 (XS)** Add `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` with user-facing copy. *AC:* the image picker opens without a crash.
- **E2-7 (XS)** Add the `UIBackgroundModes` → `remote-notification` entry. *AC:* the key is present.
- **E2-8 (S)** Add `Runner/Runner.entitlements` with `aps-environment` and reference it via `CODE_SIGN_ENTITLEMENTS` in the pbxproj. *AC:* the signed build shows the Push capability.
- **E2-9 (XS)** Add `ios/Runner/PrivacyInfo.xcprivacy` declaring UserDefaults (`CA92.1`), no tracking, and the collected data types (email, name, user ID). Add it to the Runner target. *AC:* the upload passes without an ITMS-91053 warning.
- **E2-10 (XS)** Add `ITSAppUsesNonExemptEncryption = false` (HTTPS only). *AC:* TestFlight doesn't ask about export compliance.
- **E2-11 (XS)** Switch `AppDelegate.swift` from `@UIApplicationMain` to `@main`. *AC:* it builds.
- **E2-12 (XS)** Set iPhone orientations to portrait only, to match `SystemChrome` in `main.dart`. *AC:* the plist and Dart agree.
- **E2-13 (XS)** Regenerate the iOS icons with `flutter_launcher_icons` and `remove_alpha_ios: true`. *AC:* the 1024 px icon has no alpha (App Store requirement).
- **E2-14 (XS)** Update `LaunchScreen.storyboard` to show the logo on a white background. *AC:* there's no blank white flash at launch.

## E3 · Keep Android building

- **E3-1 (S)** Migrate `android/settings.gradle` to `pluginManagement` + `dev.flutter.flutter-plugin-loader`. *AC:* Gradle sync passes.
- **E3-2 (S)** Migrate `android/app/build.gradle` to a declarative `plugins {}` block and remove `apply from: flutter.gradle`. *AC:* `flutter build apk --debug` succeeds.
- **E3-3 (XS)** Upgrade AGP to 8.11.1, the Gradle wrapper to 8.14 and Kotlin to 2.2.20, and google-services to ≥ 4.4.2. *AC:* it builds.
- **E3-4 (XS)** Add `namespace "com.royalimports.app"` and remove `package=` from the manifest. *AC:* it builds.
- **E3-5 (XS)** Use `flutter.compileSdkVersion` and `flutter.minSdkVersion`, and Java/JVM target 17. *AC:* it builds.
- **E3-6 (XS)** Remove `multidex:1.0.3`, `firebase-firestore:23.0.3` and `enableJetifier`. *AC:* it builds.
- **E3-7 (XS)** Add `POST_NOTIFICATIONS` permission, and `android:allowBackup="false"`. *AC:* the merged manifest shows both.
- **E3-8 (S)** Release signing via a gitignored `key.properties` (upload keystore generated and stored). *AC:* `flutter build appbundle --release` is signed with the upload key.

## E4 · CI/CD (Codemagic → TestFlight)

- **E4-1 (S)** Add `codemagic.yaml` with a PR workflow: `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test`. *AC:* it runs green on a PR.
- **E4-2 (S)** Add an iOS workflow: automatic code signing with the App Store Connect API key (E0-4) and `flutter build ipa`. *AC:* the build produces an `.ipa` artifact.
- **E4-3 (XS)** Publish the iOS workflow's output to TestFlight (internal group). *AC:* the build appears in TestFlight.
- **E4-4 (XS)** Set the build number automatically from the Codemagic build number (`--build-number`). *AC:* uploads aren't rejected for duplicate numbers.
- **E4-5 (XS)** Add an Android workflow that builds an `appbundle` artifact. *AC:* an artifact is produced.
- **E4-6 (XS)** Add branch rules: PR workflow on every PR, TestFlight upload on merges to `main`. *AC:* the triggers fire correctly.
- **E4-7 (XS)** Store secrets (env file, keystore) as Codemagic encrypted variables. *AC:* no secret files are in git.

> **M1 checkpoint:** a TestFlight build installs on a real iPhone and the login screen appears.

## E5 · Environments

This uses `--dart-define-from-file` instead of native flavours, to avoid editing Xcode schemes without a Mac.

- **E5-1 (S)** Create `lib/config/env.dart` that reads `API_BASE_URL` and `ENV` with `String.fromEnvironment`, then make `APIConst.baseUrl` (`lib/constants/strings.dart`) read from `Env`. *AC:* the app works with a define-file.
- **E5-2 (XS)** Add `env/dev.json`, `env/staging.json` and `env/prod.json`, and gitignore anything secret. *AC:* each file selects the right URL.
- **E5-3 (XS)** Pass the define-file per workflow in Codemagic (staging → TestFlight internal, prod → release). *AC:* the build logs show the right env.
- **E5-4 (XS)** Show an environment banner on non-prod builds. *AC:* staging builds visibly say STAGING.
- **E5-5 (S)** Run `flutterfire configure` to generate `lib/firebase_options.dart` and `GoogleService-Info.plist`. Initialise with `DefaultFirebaseOptions.currentPlatform` in `main.dart`. *AC:* Firebase initialises on iOS.

## E6 · Security

- **E6-1 (XS)** Add `flutter_secure_storage`. *AC:* the dependency resolves and builds on iOS and Android.
- **E6-2 (S)** Add a `SecureTokenStore` with read/write/delete for the token, and make `SessionManager.setAPIToken/getAPIToken` (`lib/utils/session_manager.dart`) use it. *AC:* the token isn't in UserDefaults or prefs.
- **E6-3 (XS)** Strip `token` from the `savedUser` JSON before writing (`saveUser`). *AC:* the prefs dump has no token.
- **E6-4 (S)** One-time migration on startup: move an existing prefs token into secure storage, then delete the `token` key. *AC:* upgrading users stay logged in.
- **E6-5 (S)** "Remember me" stores the **email only** (`login_screen.dart:46-50`, `getRememberUser`). *AC:* no password in prefs, and the email is still prefilled.
- **E6-6 (XS)** Migration: remove `password` from any existing `remmberuser` value. *AC:* a prefs dump after upgrade has no password.
- **E6-7 (XS)** Enable the password field's iOS autofill: set `autofillHints` on email and password, and wrap them in an `AutofillGroup`. *AC:* iOS offers Keychain passwords.
- **E6-8 (S)** `signOut()` deletes only the session keys plus secure storage (no `prefs.clear()`), and calls `AuthAPI.logout()`. *AC:* logout revokes the token on the server, and "remember me" email survives.
- **E6-9 (XS)** Restrict the Firebase iOS and Android API keys in Google Cloud Console by bundle ID / package and SHA. *AC:* the restrictions are visible in the console.
- **E6-10 (XS)** Review the Firestore and Storage security rules and lock them to deny all (they're no longer used). *AC:* the rules are deployed.

## E7 · Networking and error handling

- **E7-1 (S)** Create `lib/core/network/api_client.dart`, a Dio singleton with base URL from `Env`, connect timeout 10 s, receive timeout 30 s and an `Accept: application/json` header. *AC:* a unit test covers the config.
- **E7-2 (S)** Add an auth interceptor that reads the token from `SecureTokenStore` and omits the header when null. *AC:* no request is sent with `Bearer null`.
- **E7-3 (S)** Define `ApiFailure` as a sealed class: `network`, `timeout`, `unauthorized`, `validation(message, fieldErrors)`, `server`, `parse`. Map Dio errors and Laravel 422 JSON to it. *AC:* unit tests cover each mapping.
- **E7-4 (S)** On a 401, the interceptor clears the session and emits a global `sessionExpired` event. A listener in `main.dart` routes to Login. *AC:* revoking the token on the server sends the app to Login.
- **E7-5 (XS)** Add a log interceptor that is silent in release builds and redacts `Authorization`, `token` and `password`. *AC:* a release build prints nothing.
- **E7-6** Migrate one repository per story to `ApiClient`, keeping method signatures and returning parsed models or throwing `ApiFailure`. Each story is S unless noted, with *AC:* that feature still works on device.
  - E7-6a `AuthAPI` · E7-6b `CategoryAPI` · E7-6c `MainCategoryAPI` · E7-6d `ProductAPI` · E7-6e `BannerAPI` · E7-6f `UserAPI` · E7-6g `RestaurantAPI` · E7-6h `PartnerAPI` · E7-6i `ContractAPI` · E7-6j `OrderAPI` (M) · E7-6k `CartAPI`
- **E7-7 (XS)** Multipart uploads stop setting `Content-Type` by hand, because Dio `FormData` sets it with the boundary. Done within E7-6d/g/h/i/j. *AC:* receipt, contract and restaurant image uploads succeed.
- **E7-8 (XS)** Remove `package:http` once E7-6 is complete. *AC:* no `package:http` imports remain.
- **E7-9** Error states carry a message. Do one Cubit per story (XS each): add `final String message` to its `*Error` states and emit `failure.userMessage`. Covers Auth, Category, MainCategory, Brand, Banner, User, Restaurant, Partner, Contract, Order, Cart.
- **E7-10 (S)** Add a shared `showErrorSnackBar(context, message)` helper in `lib/widgets/` and use it in the existing `BlocListener`s. *AC:* a forced 500 shows a readable message.
- **E7-11 (XS)** Restore `try/catch` in `AuthCubit.signUp` (`lib/cubit/auth/auth-cubit.dart:13`). *AC:* a registration failure closes the loading dialog and shows the error.
- **E7-12 (XS)** Give every Cubit method a `Future<void>` return type. *AC:* the `strict_top_level_inference` count in `cubit/` is 0.

## E8 · Session and auth-flow bugs

- **E8-1 (S)** Splash handles `status == false` and every non-success by clearing the session and going to Login (`lib/screens/splash_screen.dart`). *AC:* an expired token lands on Login instead of a frozen splash screen.
- **E8-2 (XS)** Splash: remove the dead `loginModel != null` check, and guard every navigation with `mounted`. *AC:* analyze shows no warnings in this file.
- **E8-3 (S)** Extract `routeForRole(String? type)` into one function used by both Splash and Login. *AC:* there's a single role switch.
- **E8-4 (XS)** An unknown role routes to a "Your account isn't set up yet, contact admin" screen with a logout button, instead of `throw`. *AC:* unit test.
- **E8-5 (XS)** Fix `setUserId`/`getUserId` to use a constant key (`session_manager.dart:101-109`). *AC:* unit test round-trip.
- **E8-6 (XS)** Await all session writes before navigating after login (`login_screen.dart:189-194`). *AC:* the first post-login request has a token.
- **E8-7 (XS)** Remove the unused `SessionManager.user` and `selectedEmpType`, or set them properly. *AC:* no static field is left unassigned.
- **E8-8 (XS)** `SessionManager.getUser()` returns `LoginModel?` instead of force-unwrapping. Update its callers. *AC:* a fresh install doesn't throw.

## E9 · Crash reporting and logging

- **E9-1 (XS)** Add `firebase_crashlytics`. *AC:* it builds on iOS and Android.
- **E9-2 (S)** In `main.dart`, wire `FlutterError.onError` and `PlatformDispatcher.instance.onError` to Crashlytics. *AC:* a test crash shows up in the console.
- **E9-3 (XS)** Disable collection in debug, enable it in release. *AC:* debug crashes aren't reported.
- **E9-4 (S)** Upload dSYMs from Codemagic using the Crashlytics upload script post-build. *AC:* iOS stack traces are symbolicated.
- **E9-5 (XS)** Set the Crashlytics user ID (internal numeric id only) on login and clear it on logout. *AC:* crashes are attributable.
- **E9-6 (S)** Add `lib/core/logging/logger.dart` (`package:logging`, off in release builds) and replace the 21 `print` calls. *AC:* `avoid_print` count is 0.
- **E9-7** Replace `log()` calls with the logger, one PR per folder (XS each): repository, cubit, screens, utils. *AC:* no response bodies are logged in release.
- **E9-8 (XS)** `main.dart`: report Firebase init failures to the logger, and don't swallow them silently on iOS/Android. *AC:* the failure is visible in logs.

> **M2 checkpoint:** a security check passes on a TestFlight build: no token or password in UserDefaults, Crashlytics receives a test crash, and the 401 flow works.

## E10 · Push notifications (iOS first)

- **E10-1 (XS)** Upload the APNs key (E0-5) to Firebase Cloud Messaging. *AC:* FCM shows APNs as configured.
- **E10-2 (S)** Request notification permission after login, not at launch (`FirebaseMessaging.requestPermission`). *AC:* the iOS prompt appears once, after login.
- **E10-3 (XS)** On iOS, wait for the APNs token before calling `getToken()` (`getAPNSToken` retry). *AC:* the FCM token isn't null on device.
- **E10-4 (S)** Send the **FCM token** (not the API token) as `device_token` in `AuthAPI.checkStatus` and after login (per E0-11). *AC:* a push sent from the backend arrives on the device.
- **E10-5 (XS)** Listen to `onTokenRefresh` and re-send the token. *AC:* a forced refresh updates the server.
- **E10-6 (S)** Foreground messages: show an in-app banner, because iOS hides foreground pushes by default. Use `setForegroundNotificationPresentationOptions`. *AC:* a push is visible while the app is open.
- **E10-7 (S)** Notification tap (`onMessageOpenedApp` and `getInitialMessage`) opens the order if the payload has an order id, otherwise the home screen. *AC:* a tap from killed and background states navigates correctly.
- **E10-8 (XS)** Delete the commented-out awesome_notifications code (`lib/utils/notification_utils.dart`). *AC:* the file only contains live code.
- **E10-9 (XS)** Android: request the `POST_NOTIFICATIONS` runtime permission. *AC:* a push arrives on Android 13+.

## E11 · Cart and orders

- **E11-1 (S)** Define `CartState` with `items`, `count`, `isLoading`, `error` and an `inCart(productId)` getter (Equatable). *AC:* unit test.
- **E11-2 (S)** `CartCubit.load()` calls `CartAPI.list()` once after login and on pull-to-refresh. *AC:* there's one network call on entering the catalog.
- **E11-3 (S)** `add` and `remove` update state optimistically and roll back on failure, instead of re-listing the whole cart. *AC:* toggling 10 products makes 10 calls, not 20.
- **E11-4 (XS)** Use the injected `cartAPI` field (remove the inline `CartAPI()`) (`lib/cubit/cart/cart-cubit.dart`). *AC:* the Cubit is mockable.
- **E11-5 (S)** Update the `ProductCard` widgets in `view_products_screen.dart` to read `state.inCart(id)` with `BlocSelector`. *AC:* only the toggled card rebuilds.
- **E11-6 (S)** Add a cart badge in the app bar showing `count`. *AC:* the badge updates live.
- **E11-7 (S)** Split `OrderCubit` into `OrderListCubit` and `OrderMutationCubit`, provided per screen, so loading states don't leak to other screens' listeners. *AC:* changing an order's status no longer triggers dialogs on other screens.
- **E11-8 (XS)** Add `RefreshIndicator` to every list screen that lacks one. *AC:* pull-to-refresh works everywhere.
- **E11-9 (XS)** Clear cart state on logout. *AC:* switching users shows the correct cart.

## E12 · Files, PDFs and uploads on iOS

- **E12-1 (S)** Replace the hard-coded Android `Download/` path in `download()` (`lib/utils/pdf_export_utils.dart:148`): save to the app documents directory, then open the share sheet (`Printing.sharePdf` or `share_plus`). *AC:* on iPhone a receipt can be saved to Files or AirDropped.
- **E12-2 (XS)** Android: use the same share-sheet flow. *AC:* no "Failed to Download" on Android 10+.
- **E12-3 (S)** Generate invoice PDF bytes with `Isolate.run` and show a progress dialog (`lib/utils/invoice_pdf_export.dart`). *AC:* no UI jank (DevTools frame chart on device).
- **E12-4 (XS)** Verify `pdfx` viewing on iOS (`view_receipt_page.dart`). *AC:* the receipt renders on device.
- **E12-5 (S)** Restore the product image upload in `ProductAPI.add/update`, which is currently commented out. *AC:* an admin-uploaded image appears in the catalog.
- **E12-6 (XS)** Compress picked images (`imageQuality: 70`, `maxWidth: 1600`) before upload. *AC:* uploads are under 1 MB.
- **E12-7 (XS)** Contract signature: verify signature pad → PNG → upload on iPhone (`contract_sign_screen.dart`). *AC:* the contract PDF shows the signature.
- **E12-8 (XS)** `url_launcher` `tel:` and `mailto:` work on iOS. `LSApplicationQueriesSchemes` already exists, so verify it includes `tel` and `mailto`. *AC:* call and email buttons work.

## E13 · iPhone UI quality

- **E13-1** Fix `use_build_context_synchronously` (37 cases) one file per story (XS each): `home_screen`, `drawer_menu`, `manager_home_screen`, `contract_sign_screen`, `admin_home_screen`, `add_resturant_details_screen`, `add_partner_details_screen`, `loading_dialog`, and the rest. *AC:* the rule count is 0.
- **E13-2 (S)** Audit on the smallest supported device (iPhone SE 3, 375 pt) and the largest (Pro Max): log overflows. *AC:* an issue list exists, which may create follow-up XS stories.
- **E13-3 (S)** Check every screen respects the notch and home indicator (`SafeArea` / bottom padding on fixed buttons). *AC:* no content under the home indicator.
- **E13-4 (S)** Check the keyboard doesn't cover form fields (login, register, add restaurant/partner/product). *AC:* every field is reachable while typing.
- **E13-5 (S)** Test at the largest Dynamic Type size and fix clipped text in cards (remove fixed heights). *AC:* nothing is clipped at 200%.
- **E13-6 (XS)** Force the light theme (`themeMode: ThemeMode.light`) until there's a dark theme. *AC:* iOS dark mode doesn't produce unreadable screens.
- **E13-7 (S)** Replace `Fluttertoast` with the E7-10 SnackBar helper, one folder per PR (screens/admin, screens, utils). *AC:* no `fluttertoast` imports remain, and the package is removed.
- **E13-8 (S)** Add `cached_network_image` for product, banner and restaurant images, with placeholder and error widgets. *AC:* images aren't re-downloaded on scroll, and broken URLs show a fallback.
- **E13-9 (XS)** Move `SystemChrome.setPreferredOrientations` from `build()` to `main()`. *AC:* it's called once.
- **E13-10 (XS)** Show the connectivity snackbar once per transition, not on every rebuild (`main.dart` builder). *AC:* no duplicate snackbars.
- **E13-11 (XS)** iOS swipe-back works on every pushed screen. `WillPopScope` → `PopScope` (`admin/add_category_type.dart:41`). *AC:* back swipe works.
- **E13-12 (XS)** `CupertinoActivityIndicator`/adaptive spinners via `CircularProgressIndicator.adaptive()`. *AC:* loaders look native on iOS.

> **M3 checkpoint:** full role-by-role walkthrough on a physical iPhone through TestFlight, with no blocker bugs.

## E14 · Code cleanup and deprecations

- **E14-1 (S)** `dart fix --apply` (`withOpacity`, `MaterialStateProperty`, `unnecessary_this`/`new`, …). *AC:* the deprecated count drops by about 40.
- **E14-2 (XS)** `DropdownButtonFormField.value` → `initialValue` (5 sites). *AC:* 0 hits.
- **E14-3 (XS)** `AppBarTheme.color` → `backgroundColor` (`lib/theme/app_theme.dart:13,155`). *AC:* 0 hits.
- **E14-4 (S)** Fix the remaining 23 analyzer warnings (dead `??`, unused fields and elements, `must_be_immutable`, `Null?` in `models/update-main-category.dart`). *AC:* `flutter analyze` shows 0 warnings.
- **E14-5** Delete commented-out code, one folder per PR (XS each): models, repository, cubit, screens/admin, screens, utils. *AC:* there are no blocks of commented-out code.
- **E14-6 (S)** Rename the typo'd files: `categry-cubit`, `ath-state`, `delete-category copy.dart`, `main_category.dart/` folder, `order_status_screeen`, `manage_order_Screen`. *AC:* the app builds and imports are updated.
- **E14-7 (XS)** Turn on `--fatal-warnings` in the CI analyze step. *AC:* CI fails on a new warning.

## E15 · Testing

- **E15-1 (XS)** Add `mocktail` and `bloc_test` as dev deps, and a `test/fixtures/` folder with real JSON from staging (redacted). *AC:* fixtures exist for login, cart list, order list and product list.
- **E15-2 (S)** Model tests: `fromJson`/`toJson` round-trip for `LoginModel`, `CartListModel`, `OrderListModel` and the product/category models. *AC:* tests pass.
- **E15-3 (S)** `ApiClient` failure-mapping tests (from E7-3), using a Dio mock adapter. *AC:* tests pass.
- **E15-4 (S)** `SessionManager` and `SecureTokenStore` tests (save, restore, sign-out, migrations). *AC:* tests pass.
- **E15-5 (S)** `AuthCubit` `bloc_test`: login success, login failure, signUp failure. *AC:* tests pass.
- **E15-6 (S)** `CartCubit` tests: load, optimistic add, rollback. *AC:* tests pass.
- **E15-7 (S)** `OrderListCubit` and `OrderMutationCubit` tests. *AC:* tests pass.
- **E15-8 (S)** Widget test: login form validation (empty and invalid email, short password). *AC:* tests pass.
- **E15-9 (S)** Widget test: splash routing for each role, expired session and unknown role. *AC:* tests pass.
- **E15-10 (XS)** Run coverage in CI and publish the report as an artifact. *AC:* coverage is visible on each PR.
- **E15-11 (M)** `integration_test`: login → add to cart → place order, run against staging on the Codemagic iOS simulator. *AC:* green in CI (nightly).

## E16 · App Store compliance

- **E16-1 (XS)** Publish a privacy policy URL (hosted page) and add it to App Store Connect. *AC:* the URL is live.
- **E16-2 (S)** Fill in the App Privacy "nutrition label": contact info, user ID, purchases/orders, crash data, linked to user, no tracking. *AC:* submitted in App Store Connect.
- **E16-3 Account deletion** (guideline 5.1.1(v), because the app has self-registration in `register_screen.dart`):
  - **E16-3a (S)** *If E0-10 succeeded:* add Settings → "Delete account", with a confirm dialog, a call to `DELETE /_users/{id}`, then logout. *AC:* the account is gone and login fails afterwards.
  - **E16-3b (S)** *If not:* remove in-app self-registration (accounts are admin-created in this B2B model) and add a "Request account deletion" mailto link. Document this in the App Review notes. *AC:* the register entry point is removed.
- **E16-4 (XS)** Add a "Privacy policy" and "Contact support" entry in the drawer (`lib/screens/drawer_menu.dart`). *AC:* the links open.
- **E16-5 (XS)** App Review notes: demo account (E0-9), explain the B2B context and how to reach each feature. *AC:* the notes are saved in App Store Connect.
- **E16-6 (S)** Take screenshots for 6.9" and 6.5" iPhone from a staging build with realistic data. *AC:* screenshots are uploaded.
- **E16-7 (XS)** Write the store listing: subtitle, description, keywords, support URL, category (Business), age rating questionnaire. *AC:* complete in App Store Connect.
- **E16-8 (XS)** Decide on distribution. If customers are a closed set, consider **Unlisted App distribution**, which lowers review friction for B2B. *AC:* decision recorded and requested if chosen.

## E17 · Release QA and launch

- **E17-1 (S)** Write a QA test script covering each role: login, expired session, browse, cart, order, receipt, contract, push, logout. *AC:* the script is in `docs/qa.md`.
- **E17-2 (M)** Run the full QA pass on a physical iPhone (iOS 17 and iOS 18/26) through TestFlight. *AC:* no P0/P1 bugs open.
- **E17-3 (S)** External TestFlight beta with 3–5 real customers for one week. *AC:* feedback triaged and the Crashlytics crash-free rate is at least 99%.
- **E17-4 (XS)** Set version `1.0.0` in `pubspec.yaml` and tag the release. *AC:* the tag exists.
- **E17-5 (XS)** Submit for review with phased release enabled. *AC:* the app is "Waiting for Review".
- **E17-6 (XS)** Add a post-launch Crashlytics alert (email/Slack on new fatal issues). *AC:* the alert is configured.
- **E17-7 (S)** Rewrite `README.md`: setup, env files, Codemagic workflows, release steps. *AC:* a new dev can produce a TestFlight build from it.

---

## Out of scope and known risks (no backend changes)

- **Pagination.** Lists load everything. Mitigated with `ListView.builder` and image caching, and revisited if catalog or orders grow past ~1–2k items.
- **Login/OTP rate limiting, server-side role checks.** These can't be fixed from the client. Flag them to the backend owner.
- **Token refresh.** Sanctum tokens don't refresh, so a 401 means re-login (E7-4).
- **Architecture refactor** (feature-first folders, go_router, freezed). Planned for after launch.

## Critical files

`pubspec.yaml`, `lib/main.dart`, `lib/constants/strings.dart`, `lib/utils/session_manager.dart`, `lib/repository/*.dart`, `lib/cubit/**`, `lib/screens/splash_screen.dart`, `lib/screens/login_screen.dart`, `lib/utils/notification_utils.dart`, `lib/utils/pdf_export_utils.dart`, `ios/Runner/Info.plist`, `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner/AppDelegate.swift`, `android/settings.gradle`, `android/app/build.gradle`, `android/app/src/main/AndroidManifest.xml`. New files: `codemagic.yaml`, `ios/Podfile`, `lib/config/env.dart`, `lib/core/network/api_client.dart`, `lib/firebase_options.dart`.

## Verification

- **Per story:** the story's AC, a green `flutter analyze` and `flutter test`, and the Codemagic PR workflow passing.
- **M1:** a TestFlight build installs on an iPhone, and `flutter build apk --debug` succeeds.
- **M2:**
  - Check that no token or password is stored in plain text. Read prefs through a debug-only screen, or confirm on Android with `adb shell run-as`.
  - Check that the forced-401 test routes to Login.
  - Check that a Crashlytics test crash appears symbolicated.
- **M3:** a role-by-role walkthrough on a physical iPhone, plus a push sent from the backend arriving in the foreground, background and killed states.
- **M4:** the CI coverage report, the integration test green on the simulator, and App Store Connect showing every compliance section complete before submitting.
