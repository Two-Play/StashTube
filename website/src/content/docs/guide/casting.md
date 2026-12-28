---
title: Cast and background playback
description: Chromecast, AirPlay, picture-in-picture, background playback and lock screen controls.
sidebar:
  order: 6
---

## Chromecast

Tap the cast button in the player and pick a device. StashTube pauses on your phone and continues the scene on the TV at the same position. The seek bar, double tap and play/pause then control the TV. When you disconnect, the phone continues where the TV was. Closing the player ends the video on the TV. With a list (watch later, a group), the next video follows on the TV too.

Cast devices can't send headers, so StashTube puts your **API key into the stream URL** for them, and only for your server's own address. Signing in with username and password isn't enough for casting: add an API key under *Settings → Server → API key or login*. A username and password in the address (`https://user:password@host`, for a proxy's own login) can't be passed on to a TV either, so casting doesn't work through such a proxy.

The `-foss` Android build has no Chromecast support (it needs Google Play Services).

## AirPlay (iOS)

On iPhone and iPad the cast button also offers AirPlay. The system picker chooses the TV; StashTube then plays the original file (MP4/MOV) or an HLS stream there.

## Picture-in-picture

Under *Settings → Playback*, **Picture-in-picture when leaving the app** keeps the video playing in a small window when you go to the home screen. On Android the app's own window shrinks; on iOS the system's player takes over and StashTube continues at its position when you come back.

## Background playback

With **Background playback** on, the sound keeps playing when you leave the app or lock the phone. Otherwise the video pauses.

## Lock screen controls

**Show on the lock screen** (under *Settings → Playback*) puts the title, artwork and controls on the lock screen and in the notification. It's **off by default**, so nothing about what you watch appears there unless you want it.
