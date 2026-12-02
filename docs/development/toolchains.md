# Client toolchains

- Flutter **3.47.8**, framework revision `737ba8f885dc774b53b442759999a312c9461e4e`.
- Bundled Dart **3.13.7**. Keep `.flutter-version`, pubspec and lockfile consistent.
- JDK **21**, Android SDK platform **36**, build-tools **36.0.0**, NDK **28.2.13676358**.
- Gradle **9.3.1**, Android Gradle Plugin **9.1.0**, Kotlin plugin **2.4.0**; dependency settings remain in the Android project.
- C++20 compiler, CMake **3.22+**, CTest and clang-format **21.1.8**.

Install Android SDK tools and configure `JAVA_HOME` / `ANDROID_HOME` for your local
SDK. Android `local.properties` and signing files stay ignored. SDKs are tools,
not files that should be committed. No Go/Python server runtime or PostgreSQL is
required for the client. Python is optional for the pinned development formatter:

```bash
python3 -m venv .tools/format
.tools/format/bin/python -m pip install -r native-engine/tooling/requirements.txt
make native-check CLANG_FORMAT="$PWD/.tools/format/bin/clang-format"
```

For a Flutter SDK outside PATH, pass `FLUTTER=/absolute/path/to/flutter/bin/flutter`
and `DART=/absolute/path/to/flutter/bin/dart` to root Make commands. The native
library can also build directly from `native-engine/` using CMake, without Flutter.
