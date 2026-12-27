---
title: Server-Aufgaben
description: Bibliothek scannen, generieren, automatisch taggen und aufräumen, Server-Log und Version ansehen, Datenbank sichern und migrieren.
sidebar:
  order: 8
---

Die *Server-Aufgaben* öffnest du über das Kontomenü, die Seite **Du** oder *Einstellungen → Server*.

## Aufgaben

| Aufgabe | Was Stash tut |
| --- | --- |
| **Bibliothek scannen** | findet neue, geänderte und entfernte Dateien in deinen Bibliotheksordnern |
| **Generieren** | erzeugt Vorschauen, Sprites, Marker-Vorschauen, Transcodes, … (du wählst, welche) |
| **Automatisch taggen** | ordnet Darsteller, Studios und Tags anhand ihrer Namen in Dateipfaden zu |
| **Aufräumen** | entfernt Einträge, deren Dateien weg sind |

Laufende Aufgaben erscheinen mit ihrem Fortschritt und lassen sich abbrechen, einzeln oder alle auf einmal. Sind Benachrichtigungen an, sagt dir StashTube Bescheid, wenn eine Aufgabe, die du gestartet hast, endet, während die App im Hintergrund ist.

## Vorschau-Check

StashTube prüft ein paar zufällige Szenen und Marker auf fehlende Vorschaudateien und sagt dir, welche Arten fehlen, damit du weißt, wann du *Generieren* ausführen solltest. Es prüft erneut, wenn eine Aufgabe fertig ist.

## Server

- **Version** deines Stash, verglichen mit dem neuesten Release
- **Datenbank**: Schema-Version, **Backup** und **Optimieren**
- **Log**: das Server-Log von Stash

## Nach einem Stash-Update

Braucht ein Stash-Update eine Datenbank-Migration, zeigt StashTube einen Hinweis. **Migrieren** führt sie aus (Stash macht vorher ein Backup) und wartet, bis der Server wieder bereit ist. Dauert das lange, kannst du die Meldung schließen; die Migration läuft auf dem Server weiter.
