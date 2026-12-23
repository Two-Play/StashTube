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

Ein Pull Request mit einer Änderung, die Nutzer betrifft, legt eine kleine Datei in `changes/` an (Icon, englischer und deutscher Text; siehe `changes/README.md`). Vor einem Release macht ein Skript daraus eine Ankündigung, die per Pull Request nach `develop` kommt:

```bash
python3 tool/release/whats_new.py bundle --title-en "…" --title-de "…"
flutter gen-l10n
```

Der Pull Request von `develop` nach `main` schlägt fehl, solange noch Dateien da sind. Die App zeigt neue Ankündigungen nach einem Update einmal an.
