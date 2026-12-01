---
title: Architektur
description: Wie StashTube aufgebaut ist — Flutter, Riverpod, GraphQL-Codegen, media_kit und die Hauptteile der App.
sidebar:
  order: 2
---

StashTube ist eine Flutter-App für iOS und Android. Diese Seite ist ein Überblick; [`CLAUDE.md`](https://github.com/Two-Play/StashTube/blob/develop/CLAUDE.md) im Repository beschreibt jeden Teil im Detail.

## Bausteine

| Bereich | Technik |
| --- | --- |
| State | Riverpod 3, handgeschriebene Provider (keine Codegenerierung) |
| API | Die GraphQL-API von Stash, typisiert mit `graphql_codegen` |
| Video | [media_kit](https://github.com/media-kit/media-kit) (mpv) |
| Bilder | `cached_network_image` mit einem Cache, der Zugangsdaten auf dem Ursprung des Servers hält |
| Geheimnisse | `flutter_secure_storage` (Schlüsselbund / Keystore) |
| Cast | `flutter_chrome_cast`; AirPlay und Bild-in-Bild unter iOS nativ in `AppDelegate.swift` |
| Texte | `flutter gen-l10n`, englische und deutsche ARB-Dateien |

## Aufbau

```text
lib/
  main.dart, app.dart     bootstrap; shows the login or the app shell
  core/api/documents/     GraphQL documents (*.graphql) and their generated types
  core/config/            server config, theme, haptics, secret store
  core/pagination/        PagedNotifier: the generic infinite list
  data/models/            app models built from the generated types
  data/repositories/      StashRepository: the only place that talks GraphQL
  data/providers.dart     list and detail providers
  features/<feature>/     screens: home, player, shorts, library, search, edit, settings, …
  widgets/                shared UI: scene cards, feeds, previews, images
  l10n/                   ARB files and generated localizations
```

## Datenfluss

1. `serverProfilesProvider` hält die gespeicherten Server; Geheimnisse liegen im `SecretStore`.
2. `serverConfigProvider` (der aktive Server) speist den GraphQL-Client und `stashRepositoryProvider`.
3. Das Repository führt die generierten Queries aus und macht aus den Ergebnissen Modelle. Fehler werden zu einer `StashApiException` mit einer Art (Netzwerk, Anmeldung, Server, …).
4. Provider in `data/providers.dart` stellen Listen und Details bereit; UI-Code beobachtet nur sie und baut nie Queries.

Die GraphQL-Dokumente werden beim Bauen gegen das Schema von Stash geprüft. Felder, die nur neuere Stash-Versionen haben, kommen in eigene, optionale Queries, damit ältere Server weiter funktionieren.

## Shell und Player

`AppShell` hält einen Navigator pro Tab in einem `IndexedStack`, mit dem ausziehbaren Panel des Players darüber. Es gibt einen media_kit-`Player` für den Haupt-Player; der Shorts-Feed hat einen eigenen Pool aus dreien. Das Player-Panel ist ein einziges Layout, das zwischen Miniplayer und großer Seite interpoliert wird, sodass das Video-Widget während des Übergangs nie neu gebaut wird.

## Eingebaute Demo

`features/demo/` betreibt einen kleinen Stash-Nachbau auf dem Loopback-Interface: Er führt die eigenen GraphQL-Dokumente der App gegen eine Bibliothek im Speicher aus und liefert mitgelieferte Medien. Er dient der Prüfung im App Store und den Tests.
