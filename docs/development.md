# Development notes

## Code ownership

`app/lib/app` owns navigation and in-memory state; `screens` contains views,
`models` holds preview data, and `ui` contains shared widgets and styling.
`app/android` is the Kotlin platform host. Flutter's `lib/`, `test/`, assets,
`pubspec.yaml` and lockfile stay together in `app/`.

`native/` is a standalone C++20/CMake static library with public headers in
`include/`, implementation in `src/` and host tests in `tests/`. It currently
provides build metadata and a linkage smoke test only. It has no audio, network,
Flutter bridge or dependency on account storage or the backend.

Keep Flutter focused on presentation. Android lifecycle, Keystore and audio
routing belong behind Kotlin interfaces; continuous media work belongs in the
portable native library. Build the library directly with CMake when needed;
it does not require Flutter.

## Current preview

Welcome/profile setup, sample recents/contacts, favorites, search, contact editing,
keypad, call-state previews and settings operate locally. State resets when the
process restarts. Profile validation does not create an account or check username
availability. Call controls, blocking and notification preferences change preview
state only; they do not place calls, play audio or request permissions.

The preview uses fictional **32-character hexadecimal Call IDs**, which differ
from the server's **ten-digit CIDNs**. Resolve this UI/API mismatch when implementing
auth integration; do not present preview IDs as real account identities.

Inter fonts are bundled for offline use; retain [their license](../app/assets/fonts/Inter-LICENSE.txt).
Widget tests exercise navigation, validation, contact changes, call states,
appearance and small screens with enlarged text. Manual checks should cover those
flows on an emulator/phone, including clipboard input, landscape, restart and reset.
Automated tests do not establish physical-device or real-calling acceptance.

## Server API boundary

Canonical schemas live in `connect-server`; do not maintain a second master copy.
The current client reference is account API **v2**, document version **2.0.0**,
at server revision `25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f`:

- [Pinned accounts API](https://github.com/bibekjoshi01/connect-server/blob/25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f/contracts/rest/accounts-v2.openapi.yaml)
- [Pinned operational API](https://github.com/bibekjoshi01/connect-server/blob/25bb8d059ac2393f2b9af9d301c4cc5493f3ea1f/contracts/rest/health-v1.openapi.yaml)

Update this pin deliberately with the server team when adopting API changes.
Integration must preserve permanent CIDNs, renameable usernames, one active
session, seven-day absolute expiry and code-only recovery. Use verified HTTPS
and platform-backed secure storage with backup exclusion. Server database
credentials and TLS private keys must never enter the app. Authentication does
not establish peer media identity; calling/media protocols need separate design.
There is no runtime API URL configuration yet.

## Build and checks

Flutter is pinned in `app/.flutter-version`; dependencies in `app/pubspec.lock`.
The Android build pins Gradle **9.3.1**, AGP **9.1.0** and Kotlin **2.4.0**.
Keep those versions consistent with the SDKs in the root README. Ignored
`app/android/local.properties` holds machine-specific SDK paths; regenerate it
with Flutter if you move the checkout or SDK. Never commit signing credentials.

Run `make app-check` for Dart changes, `make apk` for Android/build changes and
`make native-check` for C++ changes. `make check` runs both component checks.
The formatter version is pinned in `native/tooling/requirements.txt`.
For SDKs outside `PATH`, pass absolute `FLUTTER` and `DART` executable paths.
Native host build output goes into `.build/native/`; Android output stays under
`app/build/`. Old ignored build caches may contain paths from earlier checkouts;
use a fresh native build directory or `flutter clean` in `app/` if required.

Android native cross-compilation is checked separately in `.github/workflows/validate.yml`.
Host C++ tests do not prove Android integration. Release signing, native packaging,
backend auth, signaling, media and incoming-call lifecycle are not implemented.
Android force-stop/platform restrictions prevent guaranteed incoming-call delivery.
