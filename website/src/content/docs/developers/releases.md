---
title: Releases
description: How StashTube versions are picked, built, signed and published.
sidebar:
  order: 4
---

## Branches

All work goes through pull requests into **`develop`**, the default branch. **`main`** only receives pull requests from `develop`, and every push to `main` is a release.

## Version

The pipeline picks the version: `tool/release/next_version.py` looks at the highest `v*` tag and takes the next beta after a beta, otherwise the next patch. Labels on the merged pull request steer it: `release:stable`, `release:patch`, `release:minor`, `release:major` and `release:beta`. The `version:` in `pubspec.yaml` is only for local builds.

## What a release publishes

`.github/workflows/release.yml` builds and publishes as a GitHub release:

- signed **APKs** per ABI and universal, and an **AAB**
- a universal **`-foss` APK** without Google Cast, with the same key
- an unsigned **IPA** for AltStore and SideStore
- **`SHA256SUMS`**

It then uploads to **TestFlight** and deploys **this website together with the AltStore source** (`altstore.json`) to GitHub Pages.

## What's new

A pull request with a user-facing change adds a small file in `changes/` (icon, English and German text; see `changes/README.md`). Before a release, a script turns these files into one announcement; this goes into `develop` by pull request:

```bash
python3 tool/release/whats_new.py bundle --title-en "…" --title-de "…"
flutter gen-l10n
```

The pull request from `develop` to `main` fails its check while files are left. The app shows new announcements once after an update.
