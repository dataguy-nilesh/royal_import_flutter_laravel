# Royal Imports — Required Updates

> Audit date: 2026-10-07. Verified on Flutter 3.41.4 (stable) / Dart 3.11.1 with
> `flutter pub get`, `flutter pub outdated` and `flutter analyze` run against the current working tree
> (which already contains uncommitted dependency bumps in `pubspec.yaml` / `pubspec.lock`).

---

## 0. TL;DR

| Area | State | Action |
|---|---|---|
| Dart SDK constraint | `>=2.19.5 <3.0.0`, which is wrong: the lockfile already needs Dart ≥ 3.10 / Flutter ≥ 3.38 | Change to `sdk: ^3.10.0` and add `flutter: ">=3.38.0"` |
| Unconstrained deps | 7 packages have **no version constraint** | Pin all of them with `^` ranges |
| Dead dependencies | 7 packages are unused or only used by dead code | Remove them (smaller app, fewer native SDKs) |
| Major upgrades available | `flutter_bloc` 8→9, `fluttertoast` 9→10, `cupertino_icons` 1→2, `hooks_riverpod` 2→3 (remove instead) | See §2 |
| Missing direct dep | `package:path` imported in 4 files but not declared | Add `path: ^1.9.0` |
| Discontinued transitive | `js 0.6.5` | Goes away after `flutter pub upgrade` |
| Analyzer | **330 issues** (0 errors, 23 warnings, 307 infos), including 52 deprecated-API uses | See §3–§4 |
| Android toolchain | AGP 7.2 / Gradle 7.5 / Kotlin 1.7.10 / imperative Flutter plugin apply, which **does not build** on Flutter 3.41 | See §5 |

---

## 1. `pubspec.yaml` problems

### 1.1 SDK constraint is stale

```yaml
environment:
  sdk: ">=2.19.5 <3.0.0"     # current
```

The resolved `pubspec.lock` requires `dart: ">=3.10.0 <4.0.0"` and `flutter: ">=3.38.0"`. Pub only accepts this because Dart 3 automatically reinterprets a `<3.0.0` upper bound as `<4.0.0`. The real minimum SDK isn't stated anywhere, and the language version stays at 2.19, so Dart 3 features (records, patterns, `sealed`, class modifiers) can't be used.

```yaml
environment:
  sdk: ^3.10.0
  flutter: ">=3.38.0"
```

Expect a small number of new analyzer findings after the language version moves to 3.x (e.g. `switch` exhaustiveness).

### 1.2 Unconstrained dependencies (any version may resolve)

| Package | Currently locked | Recommended constraint |
|---|---|---|
| `firebase_messaging` | 16.1.2 | `^16.7.0` |
| `hooks_riverpod` | 2.6.1 | **remove** (unused) |
| `pdf` | 3.10.1 | `^3.12.0` (3.13.1 is blocked by `printing` today) |
| `printing` | 5.14.2 | `^5.14.3` |
| `dio` | 5.3.0 | `^5.11.1`, or remove (see §2.3) |
| `path_provider` | 2.0.15 | `^2.1.6` |
| `flutter_bloc` | 8.1.6 | `^9.1.1` |

### 1.3 Package metadata

- `name: app` / `description: A new Flutter project.` are template leftovers. Renaming the package affects every `package:app/` import, so only do it alongside the folder restructure.
- `publish_to: "none"` is correct.
- `flutter_launcher_icons` config is fine. Add `adaptive_icon_background`/`adaptive_icon_foreground` for Android 8+.

---

## 2. Dependency audit (from `flutter pub outdated`)

### 2.1 Direct dependencies

| Package | Locked | Latest | Used? | Verdict |
|---|---|---|---|---|
| `flutter_bloc` | 8.1.6 | **9.1.1** | Yes, core | **Upgrade (major).** v9 needs Dart 3 and removes some deprecated APIs. Also add `equatable` (or use Dart 3 `sealed` + records) for states. |
| `firebase_core` | 4.5.0 | 4.15.0 | Init only | Upgrade. Generate `firebase_options.dart` with `flutterfire configure`. |
| `firebase_messaging` | 16.1.2 | 16.7.0 | Token only | Upgrade, and actually wire up handlers (see Production plan). |
| `cloud_firestore` | 6.1.3 | 6.10.0 | **Dead code only** | **Remove.** Only unreachable screens use it (`admin/view_categories_screen`, `admin/view_products_screen`, `super_admin/*`, `ProductCardWithRef`, model `product.dart`). It adds about 5–10 MB of native code and a long iOS pod build. |
| `firebase_storage` | 13.1.0 | 13.6.0 | One unused method | **Remove** (`_uploadInvoiceToFirebase` is never called). |
| `firebase_auth` | 6.2.0 | 6.7.0 | Import only | **Remove.** Laravel Sanctum handles auth. |
| `hooks_riverpod` | 2.6.1 | 3.4.3 | `ProviderScope` only | **Remove** together with `ProviderScope` in `main.dart`. |
| `flutter_hooks` | 0.21.3 | — | Commented out | **Remove.** |
| `expandable_page_view` | 1.0.17 | 1.3.0 | **0 imports** | **Remove.** |
| `http` | 1.6.0 | 1.6.0 | Yes, all repos | Keep for now. **Recommended:** consolidate on `dio` (interceptors, timeouts, cancellation, upload progress) and drop `http`, so the app has one networking stack. |
| `dio` | 5.3.0 | 5.11.1 | Downloads only | Upgrade, and make it the single HTTP client (see above). |
| `shared_preferences` | 2.2.0 | 2.5.6 | Yes | Upgrade. Move to `SharedPreferencesAsync`/`SharedPreferencesWithCache` (the legacy `SharedPreferences.getInstance()` API is planned for deprecation). **Move token/credentials to `flutter_secure_storage`.** |
| `connectivity_plus` | 7.0.0 | 7.3.2 | Yes | Upgrade. Code was already migrated to the `List<ConnectivityResult>` API. Note that connectivity ≠ internet reachability; consider `internet_connection_checker_plus`. |
| `fluttertoast` | 9.0.0 | **10.0.2** | 69 calls | **Replace with `ScaffoldMessenger` SnackBars** (already used elsewhere) or upgrade to 10. Fluttertoast's web/desktop support is limited, and having two feedback systems is inconsistent. |
| `image_picker` | 1.2.1 | 1.2.4 | Yes | Upgrade. iOS needs usage strings (missing, see Production plan). |
| `path_provider` | 2.0.15 | 2.1.6 | Yes | Upgrade. |
| `pdf` | 3.10.1 | 3.13.1 (3.12.0 resolvable) | Yes | Upgrade to 3.12. |
| `printing` | 5.14.2 | 5.15.1 | Yes | Upgrade. |
| `pdfx` | 2.9.2 | 2.11.0 | Yes (`view_receipt_page`) | Upgrade. The web build loads pdf.js 4.6.82 from jsDelivr in `web/index.html`. Pin it with SRI hashes or self-host. Alternative: `pdfrx` (actively maintained, pdfium-based, better on desktop). |
| `open_filex` | 4.4.0 | 4.4.0 | Yes | Up to date. |
| `signature` | 6.3.0 | 6.4.0 | Yes | Upgrade. |
| `url_launcher` | 6.3.2 | 6.3.3 | Yes | Upgrade. |
| `intl` | 0.20.2 | 0.20.3 | Yes | Upgrade. |
| `carousel_slider` | 5.1.2 | 5.1.2 | 1 file | OK. Note: it has had long maintenance gaps; Flutter's built-in `CarouselView` (Material 3, Flutter ≥ 3.24) is a first-party replacement. |
| `flutter_slidable` | 4.0.3 | 4.0.3 | 1 file | OK. |
| `dotted_border` | 3.1.0 | 3.1.0 | 1 file | OK. |
| `gap` | 3.0.1 | 3.0.1 | Yes | OK. |
| `cupertino_icons` | 1.0.5 | **2.0.0** | **0 uses** | Remove, or bump to `^1.0.9`. |
| *(missing)* `path` | transitive | 1.9.x | 4 repos import it | **Add as a direct dependency.** |

### 2.2 Dev dependencies

| Package | Locked | Note |
|---|---|---|
| `flutter_lints` | 6.0.0 | Up to date. Consider `very_good_analysis` or adding stricter rules (see §4). |
| `flutter_launcher_icons` | 0.14.4 | Up to date. |
| *(missing)* `mocktail`, `bloc_test` | — | Needed for the test plan (Production plan §7). |
| *(missing)* `build_runner`, `json_serializable` / `freezed` | — | Recommended to replace 59 hand-written models. |

### 2.3 Transitive dependencies worth noting

- **`js` 0.6.5: discontinued.** It is pulled in by an older Firebase web plugin and disappears after `flutter pub upgrade` (the "Resolvable" column shows `-`).
- `win32` 3.1.4 and `process` 4.2.4 are also dropped on upgrade.
- 92 upgradable packages are held back only by `pubspec.lock`. Running `flutter pub upgrade` (without `--major-versions`) is low-risk and should be done first.

### 2.4 Suggested target `dependencies:` block

```yaml
dependencies:
  flutter:
    sdk: flutter
  # state
  flutter_bloc: ^9.1.1
  equatable: any                  # pin to latest stable (see note)
  # networking
  dio: ^5.11.1
  # storage
  shared_preferences: ^2.5.6
  flutter_secure_storage: any     # pin to latest stable (see note)
  # firebase (messaging + crash reporting only)
  firebase_core: ^4.15.0
  firebase_messaging: ^16.7.0
  firebase_crashlytics: any       # pin to the release matching firebase_core 4.15 (see note)
  # platform / files
  connectivity_plus: ^7.3.2
  image_picker: ^1.2.4
  path_provider: ^2.1.6
  path: ^1.9.0
  open_filex: ^4.4.0
  url_launcher: ^6.3.3
  # documents
  pdf: ^3.12.0
  printing: ^5.14.3
  pdfx: ^2.11.0
  signature: ^6.4.0
  # ui
  carousel_slider: ^5.1.2
  flutter_slidable: ^4.0.3
  dotted_border: ^3.1.0
  gap: ^3.0.1
  cached_network_image: any       # pin to latest stable (see note)
  intl: ^0.20.3
```

**Note:** packages marked `any` are new additions that `pub outdated` couldn't check for this project. Add them with `flutter pub add <name>` so pub writes the current `^` constraint, then replace `any`. FlutterFire plugins have to be upgraded together.

---

## 3. Deprecated Flutter / Dart APIs in use (from `flutter analyze`)

52 `deprecated_member_use` hits:

| Deprecated API | Hits | Replacement | Where |
|---|---|---|---|
| `Color.withOpacity(x)` | 16 | `color.withValues(alpha: x)` (wide-gamut colour, Flutter 3.27+) | `manage_sub_category.dart`, `drawer_menu.dart`, `status_card.dart` … |
| `MaterialStateProperty` / `MaterialStatePropertyAll` | 24 | `WidgetStateProperty` / `WidgetStatePropertyAll` | `add_category_type.dart`, `manage_sub_category.dart`, `view_categories_screen.dart`, `view_products_screen.dart` (admin) … |
| `DropdownButtonFormField(value:)` | 5 | `initialValue:` | `add_resturant_details_screen.dart:252`, `add_manager_screen.dart:236,271`, `order_details_screen.dart:623`, `register_screen.dart:132` |
| `WillPopScope` | 1 | `PopScope(canPop:, onPopInvokedWithResult:)`, needed for Android predictive back | `admin/add_category_type.dart:41` |
| `Radio(groupValue:, onChanged:)` | 4 | Wrap in `RadioGroup` (Flutter 3.32+) | `super_admin/change_app_config_screen.dart` (dead screen, so delete it instead) |
| `AppBarTheme(color:)` | 2 | `backgroundColor:` | `theme/app_theme.dart:13,155` |

Most of these can be fixed automatically: `dart fix --dry-run`, then `dart fix --apply`.

---

## 4. Null-safety, correctness and legacy patterns

### 4.1 Analyzer warnings (23)

| Rule | Count | Examples / impact |
|---|---|---|
| `dead_null_aware_expression` | 5 | `?? fallback` on non-nullable values: `add_category_type.dart:245`, `confirm_orders.dart:86`, `contract_sign_screen.dart:155`, `view_resturant_page.dart:242,248`. The fallback never runs, so the intended null handling isn't happening. |
| `unnecessary_null_comparison` | 3 | `splash_screen.dart:37` checks `if (loginModel != null)`, which is always true, so the `else → LoginScreen` branch is dead. |
| `unused_field` / `unused_element` / `unused_local_variable` / `unused_import` / `unused_label` | 13 | `_previousResult` (main.dart), `_uploadInvoiceToFirebase`, three dead functions in `invoice_pdf_export.dart`, `_isResettingPassword` … |
| `must_be_immutable` | 1 | `ProductScreen.mainCategoryData` (`manage_product.dart:191`) is a mutable field on a widget. |
| `unnecessary_question_mark` | 1 | `models/update-main-category.dart:31` declares `Null?`, which means a field is typed as `Null`. This is a broken generated model. |

### 4.2 Important infos

| Rule | Count | Why it matters |
|---|---|---|
| `use_build_context_synchronously` | **37** | `context` used after `await` without a `mounted` check. This can throw "Looking up a deactivated widget's ancestor" or navigate from a disposed screen. Worst offenders: `home_screen.dart` (6), `drawer_menu.dart` (6), `manager_home_screen.dart` (5), `splash_screen.dart` (2). |
| `strict_top_level_inference` | 92 | Cubit methods like `login(req) async {…}` have no return type, so they are `dynamic`. Declare them as `Future<void>`. |
| `file_names` | 64 | Kebab-case and typo file names (`auth-cubit.dart`, `categry-cubit.dart`, `delete-category copy.dart`). |
| `avoid_print` | 15 | Use a logger (see Production plan). |
| `depend_on_referenced_packages` | 4 | `package:path` is not declared. |
| `unnecessary_this`, `unnecessary_new`, `prefer_collection_literals`, `use_super_parameters`, … | ~40 | Style. Mostly fixed by `dart fix`. |

### 4.3 Null-safety anti-patterns not caught by the analyzer

- **221 `!` force-unwraps** across 70 files. Examples: `SessionManager.getUser()` uses `prefs.getString(_user)!`; `CartCubit` uses `loginModel.data!.id`; `login_screen.dart` uses `state.loginModel.success!`; `addReceiptUrl` does `contract!.path` on a `File?` parameter.
- **Unchecked dynamic casts in models.** `id = json['id']` assigned to `int?` throws a `TypeError` if Laravel returns `"12"`. All 59 models are hand-written this way.
- Methods return `dynamic` because there's no return type, so call sites can't be type-checked.

### 4.4 Legacy patterns to modernise

| Pattern | Location | Modern approach |
|---|---|---|
| `.then((response) {...})` chains inside `async` functions | every repository | `final res = await …;` with status checks |
| Manual `Content-Type: multipart/form-data` header | Product, Order, Banner, Partner, Restaurant, Contract APIs | Leave it to the client. Setting it by hand drops the boundary. |
| `abstract class XState {}` + subclasses without equality | all `*-state.dart` | `sealed class` + `final class` + `Equatable` / records, and exhaustive `switch` in UI |
| Repositories instantiated inline (`CartAPI()`, `AuthAPI()`) | `CartCubit`, `SplashScreen` | Constructor injection (`RepositoryProvider` or `get_it`) |
| `SystemChrome.setPreferredOrientations` in `build()` | `main.dart` | Call once in `main()` before `runApp` |
| Static `SizeConfig` from one `MediaQuery` snapshot | `constants/size_config.dart` | `MediaQuery.sizeOf(context)`, `LayoutBuilder` |
| `Navigator.push(MaterialPageRoute(...))` ×52, role switch duplicated | splash, login | `go_router` with a redirect guard for auth and role |
| `toString().split('.').last` on enums | `enums.dart` | `EmpType.name` / `EmpType.values.byName()` (Dart 2.15+) |
| `prefs.clear()` on sign-out | `SessionManager` | Remove only the session keys |
| 2,800 lines of commented-out code | across `lib/` | Delete it; git history keeps it |

---

## 5. Platform toolchain updates

### Android, currently **unbuildable** on Flutter 3.41

| Item | Current | Required |
|---|---|---|
| Flutter Gradle plugin | `apply from: ".../flutter.gradle"` (imperative) | Declarative `plugins { id "dev.flutter.flutter-gradle-plugin" }`. The SDK's `flutter.gradle` now **throws a `GradleException`** when applied this way. |
| `settings.gradle` | Legacy `app_plugin_loader.gradle` | `pluginManagement { includeBuild(".../packages/flutter_tools/gradle") }` + `plugins { id "dev.flutter.flutter-plugin-loader" }` |
| Android Gradle Plugin | 7.2.0 | 8.11.1 (Flutter 3.41 template default; max supported 9.0) |
| Gradle wrapper | 7.5 | 8.14 (template default) |
| Kotlin | 1.7.10 | 2.2.20 (template default) |
| google-services plugin | 4.3.8 | 4.4.2+ |
| `compileSdkVersion` | 34 (hard-coded) | `flutter.compileSdkVersion` (36) |
| `minSdkVersion` | 21 | `flutter.minSdkVersion` (24). Current FlutterFire also requires ≥ 23. |
| Java / JVM target | 1.8 | 17 |
| `targetSdkVersion` | `flutter.targetSdkVersion` | OK (resolves to 36 on Flutter 3.41) |
| `namespace` | missing (uses `package=` in manifest) | `namespace "com.royalimports.app"` in `build.gradle`, and remove `package=` from the manifest (required by AGP 8) |
| Manual deps | `com.android.support:multidex:1.0.3`, `firebase-firestore:23.0.3` | Delete both. Multidex is built in from minSdk 21, the support library is pre-AndroidX, and the pinned Firestore conflicts with the FlutterFire BoM. |
| `android.enableJetifier=true` | on | Remove once no support-library deps remain (it slows builds) |
| Groovy DSL | `.gradle` | Optional: migrate to `.gradle.kts` (the new template default) |

The easiest migration path: run `flutter create --platforms=android .` in a scratch copy, then port `applicationId`, signing, the google-services plugin and manifest entries across.

### iOS

| Item | Current | Required |
|---|---|---|
| `IPHONEOS_DEPLOYMENT_TARGET` | 11.0 | **15.0** (current FlutterFire minimum; Flutter itself needs 13+) |
| `Podfile` | **missing** | Generated by `flutter build ios`. Set `platform :ios, '15.0'` |
| Firebase config | No `GoogleService-Info.plist` | Add it via `flutterfire configure` (or remove Firebase on iOS) |
| Swift Package Manager | — | Flutter 3.41 supports SPM for plugins. Consider enabling it. |

### Web / desktop

- `web/index.html` loads pdf.js from a CDN with no SRI hash.
- `Firebase.initializeApp()` with no options fails on web, macOS and Windows. The error is swallowed.
- `dart:io File` is used for uploads and PDFs, which isn't supported on web. Either drop web/desktop from the supported targets or abstract file handling with `XFile`/bytes.

---

## 6. Recommended order of work

1. Fix the Android toolchain (§5) so the app builds at all.
2. Fix the SDK constraint (§1.1), pin unconstrained deps (§1.2), add `path`, remove the 7 dead packages (§2.1): `cloud_firestore`, `firebase_storage`, `firebase_auth`, `hooks_riverpod`, `flutter_hooks`, `expandable_page_view`, `cupertino_icons`.
3. `flutter pub upgrade` (minor/patch) → build → smoke test.
4. `dart fix --apply` → clears most deprecations and style infos.
5. Fix the 37 `use_build_context_synchronously` cases and 23 warnings by hand.
6. Major upgrades one at a time: `flutter_bloc` 9, then replace or upgrade `fluttertoast`.
7. Rename files to snake_case and fix typos (one dedicated commit, IDE-assisted rename).
8. Delete commented-out code and unreachable screens.
