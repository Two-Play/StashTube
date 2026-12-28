---
title: Streamen und Hintergrundwiedergabe
description: Chromecast, AirPlay, Bild-in-Bild, Hintergrundwiedergabe und Steuerung auf dem Sperrbildschirm.
sidebar:
  order: 6
---

## Chromecast

Tippe im Player auf den Streamen-Button und wähle ein Gerät. StashTube pausiert auf deinem Handy und spielt die Szene auf dem Fernseher an derselben Stelle weiter. Zeitleiste, Doppeltippen und Play/Pause steuern dann den Fernseher. Wenn du die Verbindung trennst, macht das Handy dort weiter, wo der Fernseher war. Schließt du den Player, endet das Video auch auf dem Fernseher. Bei einer Liste (Später ansehen, eine Gruppe) folgt das nächste Video auch dort.

Cast-Geräte können keine Header senden, deshalb setzt StashTube für sie deinen **API-Schlüssel in die Stream-URL**, und zwar nur für die eigene Adresse deines Servers. Eine Anmeldung mit Benutzername und Passwort reicht zum Streamen nicht: Füge unter *Einstellungen → Server → API-Schlüssel oder Login* einen API-Schlüssel hinzu. Benutzername und Passwort in der Adresse (`https://user:password@host`, für die eigene Anmeldung eines Proxys) lassen sich ebenfalls nicht an den Fernseher weitergeben; über einen solchen Proxy funktioniert das Streamen also nicht.

Der `-foss`-Build für Android hat keine Chromecast-Unterstützung (sie braucht die Google Play-Dienste).

## AirPlay (iOS)

Auf iPhone und iPad bietet der Streamen-Button auch AirPlay an. Die Systemauswahl wählt den Fernseher; StashTube spielt dort dann die Originaldatei (MP4/MOV) oder einen HLS-Stream.

## Bild-in-Bild

Unter *Einstellungen → Wiedergabe* lässt **Bild-in-Bild beim Verlassen der App** das Video in einem kleinen Fenster weiterspielen, wenn du zum Homescreen gehst. Unter Android schrumpft das Fenster der App selbst; unter iOS übernimmt der Player des Systems, und StashTube macht an dessen Position weiter, wenn du zurückkommst.

## Hintergrundwiedergabe

Mit **Hintergrundwiedergabe** läuft der Ton weiter, wenn du die App verlässt oder das Handy sperrst. Sonst pausiert das Video.

## Steuerung auf dem Sperrbildschirm

**Auf dem Sperrbildschirm anzeigen** (unter *Einstellungen → Wiedergabe*) zeigt Titel, Bild und Steuerung auf dem Sperrbildschirm und in der Benachrichtigung. Das ist **standardmäßig aus**, damit dort nichts darüber erscheint, was du schaust, außer du willst es.
