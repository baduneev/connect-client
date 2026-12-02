# Repository split validation — 2026-12-02

The current mobile/native paths were extracted with four relevant commits from
the original combined repository. Their trees matched the original byte-for-byte
before repository documentation was updated. Runtime source, Gradle files and
lockfiles remain unchanged.

Executed from this client checkout with the existing pinned SDKs:

- Flutter lockfile enforcement, formatting and analyzer: passed.
- Flutter widget tests: all 19 passed.
- Android debug APK build: passed.
- Android `lintDebug --no-daemon`: passed.
- Native clang-format, host CMake build and CTest: passed.
- Android arm64 C++ cross-compilation with NDK 28.2.13676358: passed.
- Client-only CI YAML/shell, documentation links and Git diff checks: passed.
- Publication-tree and history checks: no server runtime source, database config,
  TLS private keys, signing files or local SDK configuration is included.

Local validation used externally installed/cached toolchains through Make
overrides. Their paths are not committed or a dependency on server source.
Client CI installs/configures its own pinned toolchains independently.

Existing SDK XML and Gradle/Kotlin deprecation warnings remain in the Android
toolchain; they did not fail these checks. No backend connection, physical-device
auth acceptance, real calling, native bridge integration or remote CI run is
claimed. Manual checkboxes remain unmarked.

Private local build state from before the split is retained under the ignored
`.build/pre-split-local-state/` directory on the original development machine.
