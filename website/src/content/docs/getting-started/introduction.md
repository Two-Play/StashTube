---
title: What is StashTube?
description: StashTube is a YouTube-style app for Android and iOS that plays your own Stash library.
sidebar:
  order: 1
---

StashTube is a mobile app for [Stash](https://github.com/stashapp/stash), the self-hosted organizer for your video collection. It feels like the YouTube app: a feed with large thumbnails, a miniplayer that keeps playing while you browse, performers and studios as channels, short portrait videos in a vertical Shorts feed and scene markers as looping Loops.

The app talks to your server's GraphQL API and plays the streams directly. There is no StashTube account, no cloud service and no analytics of its own; the included Google Cast SDK [sends data to Google](../../privacy/data/#google-cast).

## What you need

- A **Stash server** that your phone can reach, at home or through a VPN. A recent Stash release is best: features whose data an older server doesn't have are hidden instead of failing.
- An **Android** phone or tablet, or an **iPhone or iPad**.
- If your Stash has a password: an **API key** (Stash → *Settings → Security*) or your **username and password**.

:::tip
No server at hand? The login screen has **Try the demo**, a small built-in library with clips from *Big Buck Bunny*. It runs entirely on your phone.
:::

## What your server should generate

StashTube shows what Stash has generated. For the best experience run *Tasks → Generate* in Stash (or from the app, see [Server tasks](../../guide/server-tasks/)) with:

| Generated file | Used for |
| --- | --- |
| Previews (video and/or animated image) | previews in lists, marker loops |
| Sprites | thumbnails while you scrub the seek bar |
| Marker previews and screenshots | marker tiles and chapters |
| Transcodes (optional) | streams for devices that can't play the original |

## Status

StashTube is in **beta**. It's used every day, but things can still change between versions. After an update the app shows what's new once; you find all announcements again under *Settings → About*.

## Next steps

- [Install on Android](../android/)
- [Install on iOS](../ios/)
- [Connect your server](../first-start/)
