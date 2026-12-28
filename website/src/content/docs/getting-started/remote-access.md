---
title: Remote access
description: How to use StashTube away from home safely, and how to set up a reverse proxy.
sidebar:
  order: 5
---

:::caution[Not recommended: Stash on the open internet]
Making your Stash server reachable from the internet is not recommended. Use a **VPN** instead.
:::

## Use a VPN

The safest way to use StashTube on the go is to connect your phone to your home network through a VPN, for example **WireGuard** or a mesh VPN like **Tailscale**, and keep using the server's local address. Stash stays invisible to the internet, and nothing in StashTube needs to change.

If the VPN gives your server another address (Tailscale's `100.x.y.z` or a MagicDNS name), add it as a second server in StashTube, or use that address at home too.

## If you expose Stash anyway

- Use **`https://`**. Over plain `http://` your API key or password travels unencrypted. StashTube warns before connecting over HTTP to a host outside the home network.
- Use a strong password or API key and keep Stash up to date.
- Casting always puts the API key into the stream URL, because cast devices can't send headers. See [Cast and background playback](../../guide/casting/).

## Reverse proxy

Behind a reverse proxy (nginx, Caddy, Traefik, …) Stash builds the URLs of images and streams from the request it receives. If the proxy doesn't pass the original host and scheme, Stash returns URLs like `http://localhost:9999/...` instead of your public address.

StashTube only sends your credentials to the server's own origin (scheme, host and port). Media URLs that point elsewhere are loaded **without** credentials and fail on a protected server. When the app notices this, it shows a banner with both addresses.

Fix it by forwarding the headers. For nginx:

```nginx
location / {
    proxy_pass http://127.0.0.1:9999;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
}
```

Caddy forwards these headers by default (`reverse_proxy 127.0.0.1:9999`).

## Usernames and passwords in the address

You can also write credentials into the address (`https://user:password@host`). StashTube keeps them in the system's secure storage, not with the other settings, and shows the address without them. They are sent with every request, images and videos included, but not to a TV ([casting](../../guide/casting/)).
