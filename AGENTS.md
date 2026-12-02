# Client development guidance

Read [README.md](README.md) for commands and [docs/development.md](docs/development.md)
for current behavior, toolchains and the pinned server API.

- Keep Flutter presentation in `app/lib`, Android platform code in `app/android` and portable C++20 in `native/`.
- Keep standard Flutter/CMake layouts and one root Makefile. Avoid speculative modules and abstractions.
- The app is an in-memory UI preview; do not claim working authentication, audio, calls or native integration.
- Canonical API schemas belong to `connect-server`. Coordinate API changes and update the reference pin deliberately.
- Preserve the server's CIDN, session-expiry and atomic revocation rules when implementing integration. Preview hexadecimal IDs are not real CIDNs.
- Keep Android lifecycle, Keystore and audio routing behind Kotlin interfaces. Native code must remain independent of Flutter, account storage and the Go backend.
- Never commit or log secrets, tokens, credentials, private keys, audio or signing configuration. Server database credentials and TLS private keys must never enter the APK.
- Never disable TLS verification, invent cryptography or add a WebRTC engine. Review media protocols and trust assumptions before implementation.
- Pin dependencies, validate input, bound resources and use timeouts. Preserve bundled font licenses.
- Run relevant root Makefile checks and report unavailable checks honestly. Backend/host tests do not establish physical-device acceptance or reliable incoming-call delivery.
