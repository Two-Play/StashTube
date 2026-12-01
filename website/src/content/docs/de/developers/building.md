---
title: Aus dem Quellcode bauen
description: StashTube selbst mit Flutter für Android und iOS bauen und starten.
sidebar:
  order: 1
---

## Voraussetzungen

- **Flutter 3.47** (CI nutzt 3.47.6) mit Dart 3.12
- **Android:** ein aktuelles JDK und das Android SDK (Compile SDK 37)
- **iOS:** ein Mac mit Xcode und CocoaPods
- Ein Stash-Server, den dein Gerät erreicht, oder die eingebaute Demo

## Bauen und starten

```bash
git clone https://github.com/Two-Play/StashTube.git
cd StashTube
flutter pub get --enforce-lockfile
flutter run            # auf einem angeschlossenen Handy, Emulator oder Simulator
```

Um auf einem iPhone zu installieren, öffne `ios/Runner.xcworkspace` in Xcode, wähle unter *Signing & Capabilities* deine Apple-ID als Team und starte die App auf deinem Handy.

:::note
Ohne `android/key.properties`, das nur die Maintainer haben, werden Android-Release-Builds mit dem Debug-Schlüssel signiert. Sie installieren sich problemlos, können aber die offiziellen Releases nicht aktualisieren, und umgekehrt.
:::

## Prüfungen

```bash
dart analyze      # flutter_lints + riverpod_lint (flutter analyze führt keine Analyzer-Plugins aus)
flutter test      # Unit- und Widget-Tests
```

## Generierter Code

Die generierten Dateien sind eingecheckt; CI schlägt fehl, wenn sie veraltet sind.

```bash
flutter gen-l10n                                                  # nach Änderungen an lib/l10n/*.arb
flutter pub run build_runner build --delete-conflicting-outputs   # nach Änderungen an einer .graphql-Datei
tool/update_stash_schema.sh v0.31.1                               # ein anderes Stash-Schema, dann build_runner
```

Nutze `flutter pub run`, nicht `dart run`: Das `dart` des Systems ist womöglich nicht das von Flutter.

## Ohne Google Cast

`tool/fdroid_prepare.sh` macht aus einem Checkout den Build ohne Google Cast und Play-Dienste, wie F-Droid ihn braucht. Details in [`tool/fdroid/README.md`](https://github.com/Two-Play/StashTube/blob/develop/tool/fdroid/README.md).

## Demo-Server und Screenshots

```bash
tool/screenshots/demo_server.sh <work dir>   # Demo-Stash in Docker (offene Blender-Filme) auf :9999
tool/screenshots/take_screenshots.sh         # README-Screenshots im iOS-Simulator
tool/demo/make_demo_assets.sh                # Medien der eingebauten Demo; braucht ffmpeg
```

## Diese Website

Die Website liegt in `website/` und wird mit [Astro Starlight](https://starlight.astro.build) gebaut:

```bash
cd website
npm ci
npm run dev       # http://localhost:4321/StashTube/
npm run build     # nach website/dist
```

Englische Seiten liegen in `src/content/docs/`, deutsche in `src/content/docs/de/` mit denselben Dateinamen.
