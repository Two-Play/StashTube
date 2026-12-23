---
title: Was ist StashTube?
description: StashTube ist eine App im Stil von YouTube für Android und iOS, die deine eigene Stash-Bibliothek abspielt.
sidebar:
  order: 1
---

StashTube ist eine mobile App für [Stash](https://github.com/stashapp/stash), die selbst gehostete Verwaltung für deine Videosammlung. Sie fühlt sich an wie die YouTube-App: ein Feed mit großen Vorschaubildern, ein Miniplayer, der weiterspielt, während du stöberst, Darsteller und Studios als Kanäle, kurze Hochkant-Videos in einem senkrechten Shorts-Feed und Szenen-Marker als Loops, die sich wiederholen.

Die App spricht mit der GraphQL-API deines Servers und spielt die Streams direkt ab. Es gibt kein StashTube-Konto, keinen Cloud-Dienst und keine eigene Analyse; das enthaltene Google Cast SDK [sendet Daten an Google](../../privacy/data/#google-cast).

## Was du brauchst

- Einen **Stash-Server**, den dein Handy erreicht, zu Hause oder über ein VPN. Am besten eine aktuelle Stash-Version: Funktionen, deren Daten ein älterer Server nicht hat, werden ausgeblendet, statt zu scheitern.
- Ein **Android**-Handy oder -Tablet, oder ein **iPhone oder iPad**.
- Wenn dein Stash ein Passwort hat: einen **API-Schlüssel** (Stash → *Settings → Security*) oder deinen **Benutzernamen und dein Passwort**.

:::tip
Gerade keinen Server zur Hand? Der Anmeldebildschirm hat **Demo ausprobieren**, eine kleine eingebaute Bibliothek mit Clips aus *Big Buck Bunny*. Sie läuft komplett auf deinem Handy.
:::

## Was dein Server erzeugen sollte

StashTube zeigt, was Stash erzeugt hat. Am besten führst du in Stash *Tasks → Generate* aus (oder in der App, siehe [Server-Aufgaben](../../guide/server-tasks/)), mit:

| Erzeugte Datei | Wofür |
| --- | --- |
| Vorschauen (Video und/oder animiertes Bild) | Vorschauen in Listen, Marker-Loops |
| Sprites | Vorschaubilder beim Spulen in der Zeitleiste |
| Marker-Vorschauen und -Screenshots | Marker-Kacheln und Kapitel |
| Transcodes (optional) | Streams für Geräte, die das Original nicht abspielen können |

## Status

StashTube ist in der **Beta**. Die App wird täglich benutzt, aber zwischen Versionen kann sich noch einiges ändern. Nach einem Update zeigt die App einmal, was neu ist; alle Ankündigungen findest du wieder unter *Einstellungen → Über*.

## Nächste Schritte

- [Auf Android installieren](../android/)
- [Auf iOS installieren](../ios/)
- [Server verbinden](../first-start/)
