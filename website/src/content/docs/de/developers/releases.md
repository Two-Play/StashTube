---
title: Releases
description: Wie Versionen von StashTube gewählt, gebaut, signiert und veröffentlicht werden.
sidebar:
  order: 4
---

## Branches

Alle Arbeit läuft über Pull Requests nach **`develop`**, dem Standard-Branch. **`main`** bekommt nur Pull Requests von `develop`, und jeder Push auf `main` ist ein Release.

## Version

Die Pipeline wählt die Version: `tool/release/next_version.py` sieht sich den höchsten `v*`-Tag an und nimmt nach einer Beta die nächste Beta, sonst den nächsten Patch. Labels am gemergten Pull Request steuern das: `release:stable`, `release:patch`, `release:minor`, `release:major` und `release:beta`. Das `version:` in `pubspec.yaml` ist nur für lokale Builds.

## Was ein Release veröffentlicht

`.github/workflows/release.yml` baut und veröffentlicht als GitHub-Release:

- signierte **APKs** pro ABI und universal, und ein **AAB**
- eine universelle **`-foss`-APK** ohne Google Cast, mit demselben Schlüssel
- eine unsignierte **IPA** für AltStore und SideStore
- **`SHA256SUMS`**

Danach lädt es zu **TestFlight** hoch und veröffentlicht **diese Website zusammen mit der AltStore-Quelle** (`altstore.json`) auf GitHub Pages.

## Neu in StashTube

Änderungen, die Nutzer betreffen, bekommen einen Eintrag in `lib/features/whats_new/whats_new.dart` mit Texten in beiden ARB-Dateien. Die App zeigt neue Einträge nach einem Update einmal an.
