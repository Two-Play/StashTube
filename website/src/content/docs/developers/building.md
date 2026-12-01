---
title: Building from source
description: Build and run StashTube yourself with Flutter on Android and iOS.
sidebar:
  order: 1
---

## Requirements

- **Flutter 3.47** (CI uses 3.47.6) with Dart 3.12
- **Android:** a current JDK and the Android SDK (compile SDK 37)
- **iOS:** a Mac with Xcode and CocoaPods
- A Stash server reachable from your device, or the built-in demo

## Build and run

```bash
git clone https://github.com/Two-Play/StashTube.git
cd StashTube
flutter pub get --enforce-lockfile
flutter run            # on a connected phone, emulator or simulator
```

To install on an iPhone, open `ios/Runner.xcworkspace` in Xcode, choose your Apple ID as the team under *Signing & Capabilities* and run it on your phone.

:::note
Without `android/key.properties`, which only the maintainers have, Android release builds are signed with the debug key. They install fine but can't update the official releases, and the other way round.
:::

## Checks

```bash
dart analyze      # flutter_lints + riverpod_lint (flutter analyze doesn't run analyzer plugins)
flutter test      # unit and widget tests
```

## Generated code

The generated files are committed; CI fails if they're out of date.

```bash
flutter gen-l10n                                                  # after changing lib/l10n/*.arb
flutter pub run build_runner build --delete-conflicting-outputs   # after changing a .graphql file
tool/update_stash_schema.sh v0.31.1                               # another Stash schema, then build_runner
```

Use `flutter pub run`, not `dart run`: the system `dart` may not be Flutter's.

## Without Google Cast

`tool/fdroid_prepare.sh` turns a checkout into the build without Google Cast and Play Services, as F-Droid needs it. Details in [`tool/fdroid/README.md`](https://github.com/Two-Play/StashTube/blob/develop/tool/fdroid/README.md).

## Demo server and screenshots

```bash
tool/screenshots/demo_server.sh <work dir>   # demo Stash in Docker (Blender open movies) on :9999
tool/screenshots/take_screenshots.sh         # README screenshots on the iOS simulator
tool/demo/make_demo_assets.sh                # media of the built-in demo; needs ffmpeg
```

## This website

The website lives in `website/` and is built with [Astro Starlight](https://starlight.astro.build):

```bash
cd website
npm ci
npm run dev       # http://localhost:4321/StashTube/
npm run build     # into website/dist
```

English pages are in `src/content/docs/`, German ones in `src/content/docs/de/` with the same file names.
