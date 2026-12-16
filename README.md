# niscala

Niscala ("Kelola Kost Tanpa Ribet") is an Android app that helps boarding-house (kos) owners and managers handle properties, rooms, tenants, rent payments and maintenance complaints.

This repository holds the Flutter app. It renders what the API returns; the backend, which owns the business rules and the API contract, lives in [niscala-api](https://github.com/andinaufal120/niscala-api).

## Requirements

- Flutter (stable channel), Dart SDK ^3.13
- An Android device or emulator

## Development

```sh
flutter pub get    # install dependencies
flutter analyze    # static analysis
flutter test       # run tests
dart format .      # format
flutter run        # run on a connected device or emulator
```

To regenerate the launcher icon after changing the images in `assets/icon/`, run `dart run flutter_launcher_icons`.

## Running against a local API

Clone [niscala-api](https://github.com/andinaufal120/niscala-api), start it (see its README), then point the app at it. On an Android emulator the host machine is `10.0.2.2`:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Release builds must use an HTTPS URL.

### Local configuration

Per-developer settings live in a `.env` file that is not committed. Copy `.env.example` to `.env`, fill it in and pass it to Flutter:

```sh
cp .env.example .env
flutter run --dart-define-from-file=.env
```

| Key | Meaning |
|---|---|
| `API_BASE_URL` | Base URL of the API. Defaults to `http://10.0.2.2:8000`. |
| `GOOGLE_SERVER_CLIENT_ID` | OAuth **Web** client ID used to get Google ID tokens. Without it the Google buttons say that Google sign-in is not available yet. |

The Web client ID is not a secret (it ends up in the APK), but it differs per environment. To make Google sign-in work:

1. In Google Cloud, create an OAuth client of type *Android* for `com.andinaufal.niscala` with the SHA-1 of your debug or release key, and an OAuth client of type *Web*.
2. Put the Web client ID in `.env` as `GOOGLE_SERVER_CLIENT_ID`.
3. Add the same Web client ID to `GOOGLE_CLIENT_IDS` in the niscala-api environment, so the API accepts tokens issued for it.

### Opening links in the app

Invitation, password-reset and email-change links are https links on the API host. The app opens them through Android App Links: the host in the manifest is taken from `API_BASE_URL` at build time, and Android only verifies it when the API serves `/.well-known/assetlinks.json` for this app (the API needs `GOOGLE_PLAY_PACKAGE_NAME` and the signing fingerprints in `ANDROID_CERT_SHA256`; each build you test with, debug, upload or Play signing, has its own fingerprint). Without verification you can still try a link on a device or emulator by naming the app:

```sh
adb shell am start -n com.andinaufal.niscala/.MainActivity -a android.intent.action.VIEW \
  -d "https://<api-host>/invitations/<token>"
```

The same works for `/password-reset?token=<token>` and `/email-change?token=<token>`. The links of a development API point at its `INVITATION_BASE_URL`; use the same host here.

## Release build

### GitHub APK

Release Please opens or updates a release PR from Conventional Commits on `main`. The PR updates `CHANGELOG.md` and raises the app version and the Android build number in `pubspec.yaml`. When the PR merges, GitHub Actions creates a `v<version>` tag and a draft release. It builds a universal APK from that tag with the existing direct-install key, verifies the APK, attaches `app-release.apk` and `app-release.apk.sha1`, and publishes the draft.

Under **Settings > Actions > General**, allow GitHub Actions to create pull requests. Approve the checks on a Release Please PR if GitHub prompts. Create an `android-release` Actions environment and limit deployments to `main`. Configure the following there before merging the first release PR.

| Environment secrets | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Existing direct-install keystore as single-line Base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` | Signing key alias and password |
| `ANDROID_GOOGLE_SERVICES_JSON` | Production `google-services.json` for `com.andinaufal.niscala` |

| Environment variables | Value |
| --- | --- |
| `API_BASE_URL` | Production HTTPS API URL |
| `GOOGLE_SERVER_CLIENT_ID` | Production Google OAuth web client ID |
| `ANDROID_SIGNING_CERT_SHA256` | Signing certificate SHA-256 verified against the previous GitHub APK |

Keep a secure backup of the signing key. Compare the certificate with the previous GitHub APK using `apksigner verify --print-certs` before adding the key to Actions. The workflow records the Flutter version in its logs. The checksum asset contains the SHA-1 digest as 40 hex characters.

If the Android job fails, correct the cause and rerun the failed job from the original Actions run. The release stays a draft until both assets are verified. If the workflow itself needs a fix, merge the fix first. Then open **Actions > Release Please > Run workflow**, select `main`, and enter the existing draft release tag, such as `v0.7.0`. The run uses the existing tag and draft and publishes only after verifying both assets.

### Play Store bundle

Build with Flutter 3.47.8 or later on the stable channel, which includes Dart 3.13.7 or later and the Android TLS certificate validation patch. Record the output of `flutter --version` when you build the release. [Dart SDK security advisory](https://github.com/dart-lang/sdk/security/advisories/GHSA-frr6-h895-5pxp)

1. Create the upload keystore once, outside the repository, and back it up together with its passwords:

   ```sh
   keytool -genkey -v -keystore ~/niscala-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties` (ignored by git):

   ```properties
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/home/you/niscala-upload.jks
   ```

3. Put the production `API_BASE_URL` (HTTPS) and `GOOGLE_SERVER_CLIENT_ID` in `.env.production`, then build the bundle Play expects:

   ```sh
   flutter build appbundle --release --dart-define-from-file=.env.production
   ```

   The output is `build/app/outputs/bundle/release/app-release.aab`. Without `android/key.properties` the build falls back to the debug key and prints a warning; Play rejects such a bundle.

4. Before uploading, confirm the build number (`+N`) in `pubspec.yaml` exceeds the most recent Play upload. Release Please raises this number on each release.

With Play App Signing, Google re-signs the app with its own key. For Google sign-in to work on Play builds, add the *App signing key certificate* SHA-1 (Play Console, *Test and release*, *App integrity*) to the Android OAuth client for `com.andinaufal.niscala`. Keep the upload key's SHA-1 there too for release builds installed directly.

### Verify the installed release

Use a test device with the Play-delivered candidate installed to verify the app signing certificate used in production. Confirm the HTTPS host configured by `API_BASE_URL` matches the host in generated links and publishes the Play App Signing SHA-256 fingerprint for `com.andinaufal.niscala` in `/.well-known/assetlinks.json`.

For a directly installed APK, run `apksigner verify --print-certs <apk>` and compare its signing SHA-256 with the association published by the host used in that build. Record the result separately from the Play-installed candidate.

On Android 12 or later, request a fresh verification and allow the system a few minutes to complete it.

```sh
adb shell pm set-app-links --package com.andinaufal.niscala 0 all
adb shell pm verify-app-links --re-verify com.andinaufal.niscala
adb shell pm get-app-links --user cur com.andinaufal.niscala
```

Check that the expected domain reports `verified` and that link handling is allowed. With the app signed out, open an invitation, a password reset, and an email change link for a test account from outside the app and confirm each opens its matching screen. [Android App Links verification](https://developer.android.com/training/app-links/verify-applinks)

Record the git revision, Flutter version, build number, API host, signing certificate SHA-256, domain verification state, and the three routing results in the release notes or test record.

## Docs

- `docs/SPEC.md`: what the app has to do
- `docs/ACCESSIBILITY.md`: accessibility rules and how they are tested
- `CLAUDE.md`: conventions for coding agents (and a good summary for people)
- `REVIEW.md`: what code review checks

## License

[MIT](LICENSE)
