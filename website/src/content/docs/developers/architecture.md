---
title: Architecture
description: How StashTube is put together — Flutter, Riverpod, GraphQL codegen, media_kit and the app's main parts.
sidebar:
  order: 2
---

StashTube is a Flutter app for iOS and Android. This page is an overview; [`CLAUDE.md`](https://github.com/Two-Play/StashTube/blob/develop/CLAUDE.md) in the repository describes every part in detail.

## Building blocks

| Area | Technology |
| --- | --- |
| State | Riverpod 3, hand-written providers (no code generation) |
| API | Stash's GraphQL API, typed with `graphql_codegen` |
| Video | [media_kit](https://github.com/media-kit/media-kit) (mpv) |
| Images | `cached_network_image` with a cache that keeps credentials on the server's origin |
| Secrets | `flutter_secure_storage` (Keychain / Keystore) |
| Cast | `flutter_chrome_cast`; AirPlay and iOS picture-in-picture natively in `AppDelegate.swift` |
| Texts | `flutter gen-l10n`, English and German ARB files |

## Layout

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

## Data flow

1. `serverProfilesProvider` holds the saved servers; secrets sit in the `SecretStore`.
2. `serverConfigProvider` (the active server) feeds the GraphQL client and `stashRepositoryProvider`.
3. The repository runs the generated queries and turns results into models. Errors become a `StashApiException` with a kind (network, auth, server, …).
4. Providers in `data/providers.dart` expose lists and details; UI code only watches them and never builds queries.

The GraphQL documents are checked against Stash's schema at build time. Fields only newer Stash versions have go into separate, optional queries, so older servers keep working.

## Shell and player

`AppShell` keeps one navigator per tab in an `IndexedStack`, with the player's sliding panel on top. There is one media_kit `Player` for the main player; the Shorts feed has its own pool of three. The player panel is a single layout interpolated between the miniplayer and the expanded page, so the video widget is never rebuilt during the transition.

## Built-in demo

`features/demo/` runs a small Stash look-alike on the loopback interface: it executes the app's own GraphQL documents against an in-memory library and serves bundled media. It's used for the App Store review and for tests.
