# Connect Client

Android client for Connect. This repository owns the Flutter/Kotlin app and the
independently buildable portable C++ engine foundation.

```text
mobile-app/       Flutter UI, Android Kotlin host, assets and widget tests
native-engine/    Portable C++20 library, CMake and host smoke tests
contracts/       Pinned reference to the server-owned API contract
```

The current Android app is an in-memory UI preview. Authentication integration,
real calls and the native bridge remain pending. The native library currently
provides build metadata and a linkage smoke test; it is not an implemented RTC engine.
See the [screen inventory](mobile-app/README.md),
[stage boundaries](docs/development/stages.md) and
[split validation](docs/development/validation.md).

## Develop

Install the [pinned toolchains](docs/development/toolchains.md), then from this root:

```bash
make mobile-run
make mobile-check mobile-apk
make native-check
```

The debug APK is `mobile-app/build/app/outputs/flutter-apk/app-debug.apk`.
Builds need no Go backend checkout, PostgreSQL, database credentials or server `.env`.
No app runtime `.env` or API endpoint is consumed by the preview yet.

## Server boundary

[connect-server](https://github.com/bibekjoshi01/connect-server) owns the Go API,
PostgreSQL migrations, server configuration, deployment and canonical OpenAPI.
The client team follows the [pinned API reference](contracts/README.md). When
integration is approved, the app will connect to the agreed HTTPS endpoint;
server passwords and private keys must never be packaged in the APK.

The mobile/native team owns Android lifecycle and media integration. The server
team owns backend operations and later TURN hosting. API and media-security
contracts require coordination before either team changes their boundary.

Client source history was extracted from the original repository's `mobile-app/`
and `native-engine/` paths. Server source and private local state were not copied.
