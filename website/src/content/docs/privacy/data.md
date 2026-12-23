---
title: Your data
description: What StashTube stores, where it stores it and what it sends where.
sidebar:
  order: 1
---

StashTube has **no account, no analytics, no ads and no servers of its own**. It talks only to the Stash servers you add.

## What goes where

| Destination | What |
| --- | --- |
| **Your Stash server** | GraphQL requests, images, streams; your API key or session cookie; play counts, resume positions, ratings and edits |
| **Your TV** | when you cast: the stream URL with your API key |

No other service sees anything. (When *Server tasks* compares your Stash version with the latest release, it asks your server, which looks it up itself.)

## What stays on your phone

- **Server addresses** and app settings (in the app's preferences)
- **API keys, passwords, credentials in addresses and the PIN hash** in the system's secure storage: Keychain on iOS, Keystore on Android
- **Watch later**, recent searches and the "last visit" mark, per server
- **Cached images** (thumbnails, avatars), per server

Removing a server deletes its secrets, lists and cached images.

The camera is used only while you scan a server's QR code; no picture is stored or sent. A [settings backup](../../guide/settings/#backup) goes only where you send it from the share sheet.

## Credentials stay with your server

StashTube sends your API key, session cookie or password **only to your server's own origin** (scheme, host and port). If a URL that the server returns or a redirect points to another host, the request goes out without credentials. See [Security](../security/).

## Discreet by default

- **Lock screen controls** are off, so titles and artwork don't appear on the lock screen.
- **Notifications** are off. When turned on, they say only "StashTube" and are hidden on Android's lock screen.
- The [app lock, the app switcher cover and a disguised icon](../app-lock/) keep the app private on a shared phone.
