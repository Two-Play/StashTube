---
title: Troubleshooting
description: Solutions for connection problems, videos that don't play, missing previews and more.
sidebar:
  order: 1
---

## StashTube can't reach my server

- Check that the address works in your phone's browser: `http://<address>:9999`.
- Is your phone on the same network, or connected through your VPN?
- **iOS:** allow *Local Network* access under *iOS Settings → Privacy & Security → Local Network → StashTube*. StashTube says so when this is the cause.
- Stash listens on port 9999 by default. If you use another one, add it to the address.

When the server becomes unreachable while you use the app, a banner offers **Retry** and **Switch server**. Lists you already loaded stay visible and reload once the server answers again.

## "Check the API key"

The server refused the credentials. Create a new API key in Stash (*Settings → Security*) and enter it under *Settings → Server → API key or login*, or sign in with username and password.

## Images don't load behind a reverse proxy

If StashTube shows a banner about different addresses, your proxy doesn't forward the original host. See [Reverse proxy](../../getting-started/remote-access/#reverse-proxy).

## A video doesn't play or stutters

- Open the **quality** menu (HD) in the player and pick a transcode. Some codecs or containers can't be decoded on every phone.
- On a slow connection, try a lower quality or *Settings → Playback → Buffer fully before playing*.
- **Retry** in the error message reopens the stream.

## No previews, no thumbnails while scrubbing

StashTube shows what Stash generated. Run *Generate* with previews, sprites and marker previews, from Stash or from [Server tasks](../../guide/server-tasks/). The preview check there tells you what's missing.

## Casting doesn't work

- Casting needs an **API key**; username and password aren't enough, since TVs can't send cookies.
- The TV must reach the server's address. `localhost` or the demo server won't work.
- The `-foss` Android build has no Chromecast.

## Something is missing on my server

Some features need a newer Stash (for example marker ranges, studio favorites or watch statistics). StashTube hides them on older servers. Update Stash to get them.

## Still stuck?

Open an [issue on GitHub](https://github.com/Two-Play/StashTube/issues) with the app version (*Settings → About*), your platform, your Stash version (*Settings → Server*) and what happened.
