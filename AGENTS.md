# Client project rules

- Work stage by stage. The local UI preview is approved; repository separation authorizes no new auth, calling, media or security implementation. Follow `docs/development/stages.md` and request review for later stages.
- Read `docs/architecture/overview.md` and `docs/development/stages.md` before changing architecture.
- Keep Flutter presentation in `mobile-app`; continuous audio/network work belongs in native code.
- Keep `native-engine` portable C++20, independent of Flutter, Android UI, account storage and the Go backend.
- Keep Android lifecycle, Keystore, Telecom and audio routing behind Kotlin platform interfaces.
- Do not use a WebRTC engine. Implement media only within reviewed stage scope.
- Canonical versioned API contracts belong to `connect-server/contracts`. Follow the pinned contract in `contracts/README.md`; do not maintain a second authoritative schema.
- Account authentication is distinct from media identity. Preserve one active device/session and server-side atomic revocation semantics when integration is approved.
- Never invent crypto or compose an ad hoc handshake. Protocols, trust models and security changes require documented human approval before implementation.
- Never commit secrets, private keys, credentials, tokens, audio or production configuration. Never disable TLS verification.
- Server database credentials and TLS private keys must never enter the Android app.
- Do not claim guaranteed incoming-call delivery under Android force-stop or platform restrictions.
- Pin dependencies, keep logs free of sensitive data, validate inputs, bound resources and use timeouts.
- Run relevant Makefile checks; report checks that could not run honestly.
- Avoid placeholder modules and speculative abstractions. Document non-obvious decisions.
- Do not provision paid services, deploy, publish releases or add account-takeover bypasses.
