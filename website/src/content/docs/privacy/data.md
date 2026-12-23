---
title: Privacy policy
description: StashTube's privacy policy. What it stores, what it sends where, which third parties are involved and how to delete your data.
sidebar:
  order: 1
---

This is the privacy policy of the StashTube app for Android and iOS, an open source project published by [Two-Play](https://github.com/Two-Play/StashTube) on GitHub.

StashTube has **no account, no ads, no analytics of its own and no servers of its own**. The app sends its developers no data; only crash reports or feedback you share through TestFlight or an app store reach them. Your library goes only to the Stash servers you add. One third-party component, **Google Cast**, sends data to Google, [described below](#google-cast).

## What goes where

| Destination | What |
| --- | --- |
| **Your Stash server** | GraphQL requests, images, streams; your API key or session cookie; play counts, resume positions, ratings and edits |
| **Your TV** | when you cast: the stream URL with your API key |
| **Google** | from the Google Cast SDK: usage and diagnostic data, see below |

(When *Server tasks* compares your Stash version with the latest release, it asks your server, which looks it up itself.)

## Google Cast

To cast to a Chromecast, StashTube includes Google's Cast SDK. It starts with the app, also if you never cast, and Google collects data through it. StashTube's developers don't receive this data.

- **iOS:** a device ID, product interaction (how the Cast features are used) and other diagnostic data. According to the SDK's privacy manifest, the data is not linked to your identity and not used for tracking. Google uses it for analytics and, except for the device ID, to make the feature work.
- **Android:** Google describes it as the SDK's interactions with Cast devices (discovery and sessions) together with information about the phone and the app, collected anonymously to measure and improve Cast. See [Google's disclosure](https://developers.google.com/cast/docs/android_sender/data_disclosure).

StashTube has no switch to turn this collection off. The Android downloads ending in `-foss.apk` and the F-Droid build contain no Google Cast. Google handles the data under [its privacy policy](https://policies.google.com/privacy).

## Other third parties

- **Links** you open from the app (this website, GitHub, a link in your library) open in your browser, under that site's own policy. This website and the downloads are hosted by GitHub.
- **App stores and TestFlight:** Apple or Google handle downloads, and crash reports or feedback you choose to share, under their own policies. StashTube's developers can see those reports and that feedback.
- **AirPlay** (iOS) is part of the system; the TV receives the stream URL.

## What stays on your phone

- **Server addresses** and app settings (in the app's preferences)
- **API keys, passwords, credentials in addresses and the PIN hash** in the system's secure storage: Keychain on iOS, Keystore on Android
- **Watch later**, recent searches and the "last visit" mark, per server
- **Cached images** (thumbnails, avatars), per server

## How long data is kept, and how to delete it

Data on your phone stays until you remove it:

- **Removing a server** (*Settings → Server → Remove this server*) deletes its secrets, lists and cached images.
- **To remove everything**, turn off the app lock (that deletes the PIN hash), remove all servers, then delete the app. On iOS, Keychain entries can survive deleting the app, so do it in this order.
- **Files you saved or shared** (pictures, settings backups) stay where you put them.

Play counts, ratings and edits are on **your Stash server**; delete them there. Data Google collects through Cast is kept by Google; StashTube can't access or delete it.

You can withdraw permissions (camera, photos, Face ID, local network, notifications) at any time in your phone's settings.

## Contact

Questions about privacy: open an issue in the [GitHub repository](https://github.com/Two-Play/StashTube/issues/new/choose) (public), or report a security or privacy problem [privately](https://github.com/Two-Play/StashTube/security/advisories/new).

The camera is used only while you scan a server's QR code; no picture is stored or sent. A [settings backup](../../guide/settings/#backup) goes only where you send it from the share sheet.

## Credentials stay with your server

StashTube sends your API key, session cookie or password **only to your server's own origin** (scheme, host and port). If a URL that the server returns or a redirect points to another host, the request goes out without credentials. See [Security](../security/).

## Discreet by default

- **Lock screen controls** are off, so titles and artwork don't appear on the lock screen.
- **Notifications** are off. When turned on, they say only "StashTube" and are hidden on Android's lock screen.
- The [app lock, the app switcher cover and a disguised icon](../app-lock/) keep the app private on a shared phone.
