---
title: Security
description: How StashTube protects your credentials, and how to report a security problem.
sidebar:
  order: 3
---

## How credentials are protected

- **Secure storage.** API keys, passwords, credentials in server addresses and the PIN are kept in the Keychain (iOS) or the Keystore (Android), not in the app's ordinary preferences.
- **The PIN** is stored only as a salted PBKDF2-HMAC-SHA256 hash.
- **Bound to your server.** Credentials go only to your server's origin. StashTube follows redirects itself and drops the `ApiKey`, `Cookie` and `Authorization` headers as soon as a redirect leaves that origin. Images, sprites and previews from other hosts are loaded without credentials.
- **Plain HTTP over the internet** needs your confirmation.
- **Casting** is the one exception: cast devices can't send headers, so the API key is part of the stream URL the TV receives.

## Signed releases

Android releases are all signed with the same key; Android refuses an update signed with another one. The fingerprint and checksums are on the [Android page](../../getting-started/android/#checking-a-download). iOS builds come through TestFlight (signed by Apple) or are signed by AltStore/SideStore with your Apple ID.

## Reporting a vulnerability

Please **don't open a public issue** for a security problem. Report it privately on GitHub instead:

1. Open the repository's [Security tab](https://github.com/Two-Play/StashTube/security).
2. Choose [**Report a vulnerability**](https://github.com/Two-Play/StashTube/security/advisories/new).
3. Describe the problem, how to reproduce it, the app version and platform, and what an attacker could do with it.

You'll usually get an answer within a week. Problems in the Stash server itself belong to the [Stash project](https://github.com/stashapp/stash/security). The full policy is in [`SECURITY.md`](https://github.com/Two-Play/StashTube/blob/develop/SECURITY.md).
