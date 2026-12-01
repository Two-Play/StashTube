# StashTube 1.0.0-beta.11

Pre-release. The pipeline picks the version (next beta after `v1.0.0-beta.10`).

## What's new

- **Select several scenes** – hold a scene in any scene list (or "Select" in its ⋮), tap more, then add or remove tags and performers, set the studio, rate, mark as organized, merge or delete them at once.
- **Delete** – deleted scenes and images leave every list, the queue and the player's history at once (the queue goes on with the next scene); scenes (⋮, the player's More, the edit form), images (the viewer's ⋮), galleries, performers, studios, tags and groups; for scenes, images and galleries optionally with their files on disk.
- **Images** – rate them, count O's and edit their details (title, date, photographer, studio, performers, tags) from the viewer's ⋮ or the info that opens when you swipe an image up.
- **Saved filters** – save the current filter, search and sort as a chip, in the web UI's format so Stash shows it too, and the list switches to it; hold a chip to rename or delete it.
- **Duplicate scenes** – on the "You" page: groups of look-alike videos (Stash's phashes) with their files compared and the best marked; play, delete, or merge them into one.
- **Database migration** – after a Stash update the app offers to migrate the database (Stash backs it up first) and waits until the server is ready.

## Changes

- Use the frame on screen as the scene's cover (More in the player).
- Gallery chapters as chips on the gallery page; start one at an image from the viewer's ⋮, and make any image the gallery's cover.
- Merge other performers or tags into one, from its edit form.
- Server tasks: the Stash version and whether an update is out (opens the release page), the server log, backing up and optimizing the database, "Stop all" for running jobs.

## Not tested on a device yet

Everything above against a real Stash server (the demo and the tests only): especially deleting files, merging, the bulk changes, saved filters in the web UI and the migration.
