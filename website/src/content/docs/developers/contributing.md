---
title: Contributing
description: How to report bugs, suggest ideas and contribute code or translations to StashTube.
sidebar:
  order: 3
---

Bug reports, ideas, translations and pull requests are all welcome.

:::caution
Found a security problem? Don't open an issue; [report it privately](../../privacy/security/#reporting-a-vulnerability).
:::

## Bugs and ideas

Open an [issue](https://github.com/Two-Play/StashTube/issues) with the app version (*Settings → About*), your platform, your Stash version (*Settings → Server*), what you did and what happened. Screenshots or a screen recording help a lot.

Ideas fit best as an issue first, so we can talk about them before you spend time on code. The planned work is in [`docs/BACKLOG.md`](https://github.com/Two-Play/StashTube/blob/develop/docs/BACKLOG.md) (in German).

## Making a change

1. Fork the repository and branch **from `develop`**: `feature/<what>`, `fix/<what>` or `docs/<what>`.
2. Make the change, with tests.
3. Run `dart analyze` and `flutter test`.
4. Regenerate and commit generated code if you changed `.arb` or `.graphql` files.
5. Open a pull request into `develop`.

## Conventions in short

- **Riverpod 3**, hand-written providers; `Notifier` classes instead of `StateProvider`.
- Only `StashRepository` talks GraphQL; UI watches providers.
- **No UI text as string literals**: add keys to `app_en.arb` and `app_de.arb` and use `context.l10n`.
- Server images through `StashImage` or `ChannelAvatar`, which add the credentials.
- Colors from the theme's color scheme, so the user's accent applies.
- Never commit secrets.

The full guide is [`CONTRIBUTING.md`](https://github.com/Two-Play/StashTube/blob/develop/CONTRIBUTING.md).

## Translations

All texts are in `lib/l10n/app_en.arb` (the template) and `app_de.arb`. A new language is a new `app_<code>.arb` with the same keys. The pages of this website are in `website/src/content/docs/` (English) and `website/src/content/docs/de/` (German).
