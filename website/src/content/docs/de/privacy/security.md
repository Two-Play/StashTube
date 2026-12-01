---
title: Sicherheit
description: Wie StashTube deine Zugangsdaten schützt, und wie du ein Sicherheitsproblem meldest.
sidebar:
  order: 3
---

## Wie Zugangsdaten geschützt sind

- **Sicherer Speicher.** API-Schlüssel, Passwörter, Zugangsdaten in Server-Adressen und die PIN liegen im Schlüsselbund (iOS) oder im Keystore (Android), nicht in den gewöhnlichen Einstellungen der App.
- **Die PIN** wird nur als gesalzener PBKDF2-HMAC-SHA256-Hash gespeichert.
- **An deinen Server gebunden.** Zugangsdaten gehen nur an den Ursprung deines Servers. StashTube folgt Weiterleitungen selbst und lässt die Header `ApiKey`, `Cookie` und `Authorization` weg, sobald eine Weiterleitung diesen Ursprung verlässt. Bilder, Sprites und Vorschauen von anderen Hosts werden ohne Zugangsdaten geladen.
- **Einfaches HTTP über das Internet** braucht deine Bestätigung.
- **Streamen** ist die einzige Ausnahme: Cast-Geräte können keine Header senden, deshalb ist der API-Schlüssel Teil der Stream-URL, die der Fernseher bekommt.

## Signierte Releases

Android-Releases sind alle mit demselben Schlüssel signiert; Android lehnt ein Update ab, das mit einem anderen signiert ist. Fingerabdruck und Prüfsummen stehen auf der [Android-Seite](../../getting-started/android/#download-prüfen). iOS-Builds kommen über TestFlight (von Apple signiert) oder werden von AltStore/SideStore mit deiner Apple-ID signiert.

## Sicherheitslücke melden

Bitte **eröffne kein öffentliches Issue** für ein Sicherheitsproblem. Melde es stattdessen vertraulich auf GitHub:

1. Öffne den [Security-Tab](https://github.com/Two-Play/StashTube/security) des Repositorys.
2. Wähle [**Report a vulnerability**](https://github.com/Two-Play/StashTube/security/advisories/new).
3. Beschreibe das Problem, wie man es nachstellt, App-Version und Plattform, und was ein Angreifer damit anfangen könnte.

Eine Antwort bekommst du meist innerhalb einer Woche. Probleme im Stash-Server selbst gehören zum [Stash-Projekt](https://github.com/stashapp/stash/security). Die vollständige Richtlinie steht in [`SECURITY.md`](https://github.com/Two-Play/StashTube/blob/develop/SECURITY.md).
