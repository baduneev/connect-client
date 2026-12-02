# Client architecture

The client repository owns `mobile-app/` and `native-engine/`. The independent
server repository owns Go account behavior, PostgreSQL, API contracts and hosting.
The repository split changes ownership/build boundaries only; no new auth, media
protocol or runtime integration is introduced.

## Current implementation

Flutter `lib/app/` owns navigation/local state, `lib/screens/` owns views and
`lib/ui/` owns shared styling. Kotlin remains in `mobile-app/android/` for Android
hosting and later lifecycle/Keystore/audio-routing interfaces. Preview state is
in memory only; the app makes no backend calls and plays no call audio.

`native-engine/` is portable C++20 with its own CMake build. It has no Flutter,
Android UI, database or backend dependency. Only build metadata/linkage tests
exist. The JNI/FFI bridge and packaging into the Android app remain deferred.

## Future integration boundary

After review, mobile application code will call versioned HTTPS APIs using the
[pinned server contract](../../contracts/README.md). Private sessions belong
behind Kotlin-backed secure storage with backup exclusion. Flutter remains the
presentation layer; continuous audio/network work belongs outside the UI isolate.

Account authentication does not establish peer media identity. Calling, signaling,
E2EE, STUN/TURN and incoming-call lifecycle require their approved stages. No
custom crypto handshake or WebRTC engine is authorized. No server credentials,
media keys or plaintext audio may be placed in ordinary signaling.

The two projects build independently. Server runtime and database services are
not dependencies of the client build. Real integrated flows will require a
reachable server and correctly verified TLS at runtime.
