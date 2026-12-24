---
title: FAQ
description: Frequently asked questions about StashTube.
sidebar:
  order: 2
---

## Is StashTube free?

Yes. It's free and open-source software under the [AGPL-3.0](https://github.com/Two-Play/StashTube/blob/develop/LICENSE), without ads or in-app purchases.

## Is it an official Stash app?

No. StashTube is an independent project and isn't affiliated with or endorsed by the Stash project. "Stash" only names the server software it connects to.

## Does StashTube collect any data?

StashTube itself sends its developers nothing (only reports you share through TestFlight or an app store reach them): there is no account and no server of theirs, and your library goes only to your server. The included Google Cast SDK does send Google usage and diagnostic data (on iOS including a device ID). See the [privacy policy](../../privacy/data/#google-cast).

## Why isn't it in the App Store or Play Store?

StashTube is in beta. On Android, GitHub releases with Obtainium give you every update right away; on iOS, TestFlight and AltStore do the same.

## Which Stash versions work?

A recent release is best. Features whose data an older server lacks are hidden rather than failing. After a Stash update that needs a database migration, StashTube offers to run it.

## Can I use it on a tablet?

Yes. On tablets and in landscape StashTube uses a navigation rail, lists with several columns and a player beside *Up next*.

## Does it work offline?

No. StashTube streams from your server and doesn't download videos.

## Which languages are there?

English and German. Translations are welcome; see [Contributing](../../developers/contributing/).
