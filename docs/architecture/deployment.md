# Client builds and release boundary

`make mobile-apk` builds a debug APK for development. The native foundation builds
independently; no JNI/FFI integration or production release pipeline is implemented.
Kotlin and Flutter ship in the same Android app. The portable native library will
be bundled with the app only after its reviewed integration stage.

Google Play distribution later needs release signing and an Android App Bundle.
Signing keys, service credentials, backend database URLs and TLS private keys
must never enter this repository or the APK. The current package identifier is
provisional and debug signing is not production signing.

The server is deployed independently by the backend team from
[connect-server](https://github.com/bibekjoshi01/connect-server). The future client
will be configured with its public HTTPS/WSS address and reviewed network/TLS
behavior. API contract compatibility must be maintained for installed app versions.

Remote hosting, public TURN, Play publishing and paid services require their own
approval. No deployment or publishing is performed by the source split.
