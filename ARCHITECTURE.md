# ARCHITECTURE.md — Niscala mobile app

> **Audience:** coding agents working in this repository.
> **Scope:** how the Flutter app is built, up to the API boundary. What the app has to do is in `docs/SPEC.md`; this file does not repeat it. Backend internals are not documented here.
> Update this file in the same PR as any change to the structure it describes.

## 1. Layout

```
lib/
  main.dart, app.dart        # entry point, MaterialApp.router, theme, Locale('id')
  core/
    api/                     # HTTP client, error mapping, providers for the generated client
    session/                 # tokens, secure storage, session state
    push/                    # FCM token registration and opened pushes, behind PushMessaging
    billing/                 # Google Play Billing purchases, behind PlayBilling
    shell/                   # bottom-navigation shells and the account screen
    widgets/                 # shared widgets (status badge, empty/error states, dialogs, the re-authentication dialog)
    router.dart              # routes and the role-based redirect
    tokens.dart              # design tokens: colour, type, spacing, radius, status colours
    theme.dart               # maps the tokens into ThemeData
    format.dart              # money and date display
  features/<area>/           # added per feature: data/ (repositories) and ui/ (screens)
packages/niscala_api/        # generated Dart client (never hand-edited)
api/openapi.json             # exported OpenAPI document (never hand-edited)
tool/generate_api_client.sh  # refreshes the two above from a niscala-api git ref
test/                        # mirrors lib/; shared helpers in test/helpers/
```

## 2. Stack

Riverpod 3 (no code generation) for state and dependency injection, `go_router` for navigation, `flutter_secure_storage` for tokens, `device_info_plus` for the device sent at login, `google_sign_in` for Google ID tokens (behind `GoogleIdentity`), `firebase_messaging` for push (FCM, Android; `android/app/google-services.json` is local and not committed), `in_app_purchase` for Google Play Billing (behind `PlayBilling`; the API verifies the purchase token), `screen_brightness` to brighten the invitation QR screens (behind `ScreenBrightnessControl`, app window only), `url_launcher` to open the privacy policy in the browser and the Tenant support email draft (behind `ExternalLinkOpener`), `intl` with `flutter_localizations` for Indonesian formatting. Plus Jakarta Sans is bundled under `assets/fonts/`; the app fetches no fonts at run time.

## 3. The API boundary

- The generated client in `packages/niscala_api` is the only code that knows endpoint paths and wire types. Feature repositories wrap it and turn failures into `ApiFailure {code, field, statusCode}` (`core/api/api_failure_mapper.dart`). Screens never see HTTP exceptions.
- Local configuration comes from `--dart-define-from-file=.env` (see `.env.example`): `API_BASE_URL`, `GOOGLE_SERVER_CLIENT_ID` and the optional comma-separated `INVITATION_SCAN_LEGACY_HOSTS`. Plain `--dart-define` also works.
- The base URL comes from `--dart-define=API_BASE_URL` (default `http://10.0.2.2:8000`, the host machine seen from an Android emulator). Debug builds may use plain HTTP; release builds are HTTPS only.
- `AuthHttpClient` adds the bearer token to every request. When the API answers `401` with `ACCESS_TOKEN_INVALID` it refreshes the token pair once (one refresh shared by concurrent requests) and retries the request once. A failed refresh ends the session.
- Error text shown to the user is Indonesian, mapped from `ApiFailure.code` in `core/api/error_messages.dart`. The API's English message is never displayed. Unknown codes and `VALIDATION_FAILED` show the generic message; a field error is shown next to its field using `ApiFailure.field`.
- Binary bodies bypass the typed methods: a receipt image is read from the raw response of `getReceiptWithHttpInfo` (`bodyBytes`), because the generated `getReceipt` returns nothing; a complaint photo is read the same way from `getComplaintPhotoWithHttpInfo`. A receipt or complaint photo is uploaded as a multipart file through `uploadReceipt` or `uploadComplaintPhoto`. Both are chosen through `ImageChooser` (`core/image_chooser.dart`, over `image_picker`), which re-encodes camera photos to JPEG first.
- Property address search uses the generated API client; selected provider IDs are sent with the display address for backend revalidation. Manual addresses have no selected provider ID and verification is displayed from the API.
- Complaint filters and lifecycle actions use the API contract. Complaint PATCH serialization preserves omitted fields and supports an explicit urgency clear.
- The pending installment queue displays the optional tenant, room and property context returned by the API; responses without it retain the schedule-only card.
- The app computes no backend value (billing, occupancy, risk, gating). Where a screen needs a value the API does not provide, that is a contract gap.
- A successful tenant add or edit invalidates the cached management payment overview, the tenant's bills, and the property's payable bills. These views show the refreshed API data.

## 4. Session and routing

`SessionController` holds `SessionLoading`, `SignedOut` (with `accountDeleted` after the user deleted their own account, so the login screen can confirm it) or `SignedIn(role, emailVerified)`, persists tokens in secure storage and implements `TokenSource` for the HTTP client. Android backup is disabled; the legacy and modern backup and device-transfer rules also exclude the secure storage preferences, including their key storage, so a session is not transferred to another device. `NiscalaApp` restores the stored session at start-up. It also checks the server with an unauthenticated `GET /health` at start-up and on every resume (`serverStatusProvider`). This wakes a cold backend before the first real request. While the last check failed, `ServerStatusBanner` (installed through `MaterialApp.router`'s `builder`) shows above every route.

Signing in raises `sessionGenerationProvider`. `apiClientProvider` watches it, so every repository and every value cached through one starts empty for the next user. Signing out raises nothing and refetches nothing.

On ordinary signed-out start-up, the router opens `/selamat-datang` until the installation’s welcome completion flag is set, then opens `/pilih-peran`. Completing or skipping welcome, or using its registration shortcut, sets the flag. It is independent of session tokens and scoped to the installation. Existing direct authentication routes and App Links retain priority. The picker supplies an optional sign-in heading label. Authenticated routing continues to use `SignedIn.role`.

`redirectFor(state, location)` in `core/router.dart` is a pure function and the single place that decides where a session may be:

| Session                          | Goes to                                                         |
|----------------------------------|-----------------------------------------------------------------|
| loading                          | `/memuat`                                                       |
| signed out                       | `/masuk` (auth routes `/masuk`, `/daftar`, `/aktivasi`, `/lupa-kata-sandi`, `/atur-ulang-kata-sandi`, `/selamat-datang`, `/pilih-peran` stay put) |
| signed in, email not verified    | `/verifikasi-email`                                             |
| owner or manager                 | management shell, `/beranda` and siblings                       |
| tenant                           | tenant shell, `/penyewa/beranda` and siblings                   |
| admin                            | admin layout, `/admin` (user accounts), `/admin/:accountId`     |

Each shell is a `StatefulShellRoute` with a bottom navigation bar (SPEC §6a).

Links that Android opens in the app (invitation, password reset and email change) arrive as the router's location. `isAppLink` recognises the three paths, and `redirectForLink` maps them by session to the existing screens with the token in the query (`/aktivasi?token=`, `<akun>/undangan?token=`, `/atur-ulang-kata-sandi?token=`, `/konfirmasi-email-baru?token=`); while the session is loading the link route shows the loading screen. A signed-in user stays on their home for reset and email-change links, and an Owner or Admin for invitation links. The manifest's intent filter takes its host from the `API_BASE_URL` dart-define through the `appLinkHost` manifest placeholder in `android/app/build.gradle.kts`; the paste flows remain for links opened elsewhere.

Activation and signed-in acceptance also share the invitation entry controls. They open the Android QR camera only from the scan action, using `mobile_scanner` with QR recognition. The scanner returns text to the invitation entry, which checks the configured API host and optional legacy hosts before requesting the existing invitation preview. Paste is explicit and only fills the editable field. Both screens retain manual token entry.

## 5. UI conventions

- Colours, type, spacing and radii come from `tokens.dart` through `buildTheme()` and the `NiscalaTokens` extension; widgets do not hard-code them. Form fields are wrapped in `LabeledField`.
- A status is always shown with its text label; `StatusBadge(label, tone, icon)` takes the label from a data table owned by the feature (SPEC §5), so colour never carries meaning alone.
- Empty, error and confirmation states use `EmptyState`, `ErrorView` and `showConfirmDialog`.
- Money and dates go through `formatRupiah` and `formatDate`.
- Google account actions use the shared `GoogleButton` with Google's bundled multicolour G. The visible Indonesian text provides the button's accessible name.
- Every screen is covered by the shared accessibility checks in `test/helpers/a11y.dart` (`docs/ACCESSIBILITY.md` §3).

## 6. Testing

Tests are written before the code (`CLAUDE.md`, Workflow). Widget tests override the providers that cross the boundary (`sessionStoreProvider`, `refreshTokensProvider`, `logoutProvider`, `healthRepositoryProvider`, `googleIdentityProvider`, `playBillingProvider`, `screenBrightnessProvider`, `externalLinkOpenerProvider`, and each feature's repository provider) with fakes from `test/helpers/fakes.dart`; no test calls a real server.

## 7. Open points

The minimum Android version (TBD-2) is in `docs/SPEC.md` §10.
