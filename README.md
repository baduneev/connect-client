# Connect Client

Android application built with Flutter/Kotlin and a portable C++ foundation.
The Go API lives in [connect-server](https://github.com/bibekjoshi01/connect-server).

The app currently runs an in-memory UI preview. It has no backend authentication,
real calling, audio or native bridge. No server, PostgreSQL or `.env` is needed
to build or explore the preview.

## Setup

Install Flutter **3.47.8** (bundled Dart **3.13.7**), JDK **21** and the Android SDK:
platform **36**, build-tools **36.0.0**, NDK **28.2.13676358**.
Put Flutter/Dart on `PATH` and configure `JAVA_HOME` and `ANDROID_HOME`.
Run `flutter doctor` to verify your setup.

For native development, install a C++20 compiler, CMake **3.22+**, CTest and
clang-format **21.1.8**. Python is optional for installing the pinned formatter:

```bash
python3 -m venv .tools/format
.tools/format/bin/python -m pip install -r native/tooling/requirements.txt
```

## Run and build

Run commands from this repository's root with an emulator running or a phone connected:

```bash
make run
make run ARGS="-d DEVICE_ID"  # Choose a device, if needed
make apk
```

The debug APK is `app/build/app/outputs/flutter-apk/app-debug.apk`.
Release signing and publishing are not configured.

## Commands

```bash
make help         # List commands
make deps         # Resolve locked Flutter dependencies
make run          # Launch the Android app
make apk          # Build the debug APK
make app-check    # Dart formatting, analyzer and widget tests
make native-test  # Build and run portable C++ tests
make check        # Check and test both components
make build        # Build the native library and debug APK
make format       # Format Dart and C++ source
```

If you installed the formatter above, pass its absolute path:

```bash
make native-check CLANG_FORMAT="$PWD/.tools/format/bin/clang-format"
```

## Layout

```text
app/                 Flutter project, assets, Android host and widget tests
  lib/               Dart application code
  android/           Kotlin host and Android build configuration
  test/              Flutter widget tests
native/              Portable C++ library, CMake and host tests
docs/development.md  Current behavior, API reference and development notes
Makefile             All development commands
```

Read [development notes](docs/development.md) before adding integration or changing
build configuration. [AGENTS.md](AGENTS.md) contains concise coding-agent guidance.
