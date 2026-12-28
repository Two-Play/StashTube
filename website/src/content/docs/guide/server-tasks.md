---
title: Server tasks
description: Scan, generate, auto tag and clean your library, see the server's log and version, back up and migrate the database.
sidebar:
  order: 8
---

*Server tasks* open from the account sheet, the **You** page or *Settings → Server*.

## Tasks

| Task | What Stash does |
| --- | --- |
| **Scan** | finds new, changed and removed files in your library folders |
| **Generate** | creates previews, sprites, marker previews, transcodes, … (pick which) |
| **Auto tag** | matches performers, studios and tags by name in file paths |
| **Clean** | removes entries whose files are gone |

Running jobs show with their progress and can be stopped, one by one or all at once. If notifications are on, StashTube tells you when a job you started ends while the app is in the background.

## Preview check

StashTube checks a few random scenes and markers for missing preview files and tells you which kinds are missing, so you know when to run *Generate*. It checks again when a job finishes.

## Server

- **Version** of your Stash, compared with the latest release
- **Database**: schema version, **backup** and **optimize**
- **Log**: Stash's server log

## After a Stash update

When a Stash update needs a database migration, StashTube shows a banner. **Migrate** runs it (Stash makes a backup first) and waits until the server is ready again. If that takes long, you can close the message; the migration goes on on the server.
