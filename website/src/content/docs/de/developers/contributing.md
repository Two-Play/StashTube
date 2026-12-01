---
title: Mitmachen
description: Wie du Fehler meldest, Ideen vorschlägst und Code oder Übersetzungen zu StashTube beiträgst.
sidebar:
  order: 3
---

Fehlerberichte, Ideen, Übersetzungen und Pull Requests sind alle willkommen.

:::caution
Ein Sicherheitsproblem gefunden? Eröffne kein Issue; [melde es vertraulich](../../privacy/security/#sicherheitslücke-melden).
:::

## Fehler und Ideen

Eröffne ein [Issue](https://github.com/Two-Play/StashTube/issues) mit der App-Version (*Einstellungen → Über*), deiner Plattform, deiner Stash-Version (*Einstellungen → Server*), was du getan hast und was passiert ist. Screenshots oder eine Bildschirmaufnahme helfen sehr.

Ideen passen am besten zuerst in ein Issue, damit wir darüber reden können, bevor du Zeit in Code steckst. Die geplante Arbeit steht in [`docs/BACKLOG.md`](https://github.com/Two-Play/StashTube/blob/develop/docs/BACKLOG.md) (auf Deutsch).

## Eine Änderung beitragen

1. Forke das Repository und zweige **von `develop`** ab: `feature/<was>`, `fix/<was>` oder `docs/<was>`.
2. Nimm die Änderung vor, mit Tests.
3. Führe `dart analyze` und `flutter test` aus.
4. Erzeuge generierten Code neu und committe ihn, wenn du `.arb`- oder `.graphql`-Dateien geändert hast.
5. Öffne einen Pull Request nach `develop`.

## Konventionen in Kürze

- **Riverpod 3**, handgeschriebene Provider; `Notifier`-Klassen statt `StateProvider`.
- Nur `StashRepository` spricht GraphQL; die UI beobachtet Provider.
- **Kein UI-Text als String-Literal**: Füge Schlüssel zu `app_en.arb` und `app_de.arb` hinzu und nutze `context.l10n`.
- Server-Bilder über `StashImage` oder `ChannelAvatar`, die die Zugangsdaten hinzufügen.
- Farben aus dem Farbschema des Themes, damit die Akzentfarbe des Nutzers überall gilt.
- Niemals Geheimnisse committen.

Die vollständige Anleitung ist [`CONTRIBUTING.md`](https://github.com/Two-Play/StashTube/blob/develop/CONTRIBUTING.md).

## Übersetzungen

Alle Texte stehen in `lib/l10n/app_en.arb` (der Vorlage) und `app_de.arb`. Eine neue Sprache ist eine neue `app_<code>.arb` mit denselben Schlüsseln. Die Seiten dieser Website liegen in `website/src/content/docs/` (Englisch) und `website/src/content/docs/de/` (Deutsch).
