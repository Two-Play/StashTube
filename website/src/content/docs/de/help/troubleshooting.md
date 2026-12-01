---
title: Fehlerbehebung
description: Lösungen für Verbindungsprobleme, Videos, die nicht abspielen, fehlende Vorschauen und mehr.
sidebar:
  order: 1
---

## StashTube erreicht meinen Server nicht

- Prüfe, ob die Adresse im Browser deines Handys funktioniert: `http://<address>:9999`.
- Ist dein Handy im selben Netzwerk, oder über dein VPN verbunden?
- **iOS:** Erlaube den Zugriff aufs *Lokale Netzwerk* unter *iOS-Einstellungen → Datenschutz & Sicherheit → Lokales Netzwerk → StashTube*. StashTube sagt dir, wenn das die Ursache ist.
- Stash lauscht standardmäßig auf Port 9999. Nutzt du einen anderen, füge ihn der Adresse hinzu.

Wird der Server unerreichbar, während du die App nutzt, bietet ein Hinweis **Erneut versuchen** und **Server wechseln** an. Schon geladene Listen bleiben sichtbar und laden neu, sobald der Server wieder antwortet.

## „Prüfe API-Schlüssel oder Login“

Der Server hat die Zugangsdaten abgelehnt. Erstelle in Stash einen neuen API-Schlüssel (*Settings → Security*) und gib ihn unter *Einstellungen → Server → API-Schlüssel oder Login* ein, oder melde dich mit Benutzername und Passwort an.

## Bilder laden hinter einem Reverse Proxy nicht

Zeigt StashTube einen Hinweis zu unterschiedlichen Adressen, leitet dein Proxy den ursprünglichen Host nicht weiter. Siehe [Reverse Proxy](../../getting-started/remote-access/#reverse-proxy).

## Ein Video spielt nicht ab oder ruckelt

- Öffne im Player das Menü **Qualität** (HD) und wähle einen Transcode. Manche Codecs oder Container lassen sich nicht auf jedem Handy dekodieren.
- Bei einer langsamen Verbindung probier eine niedrigere Qualität oder *Einstellungen → Wiedergabe → Vor dem Abspielen vollständig puffern*.
- **Erneut versuchen** in der Fehlermeldung öffnet den Stream neu.

## Keine Vorschauen, keine Vorschaubilder beim Spulen

StashTube zeigt, was Stash erzeugt hat. Führe *Generieren* mit Vorschauen, Sprites und Marker-Vorschauen aus, in Stash oder in den [Server-Aufgaben](../../guide/server-tasks/). Der Vorschau-Check dort sagt dir, was fehlt.

## Streamen funktioniert nicht

- Streamen braucht einen **API-Schlüssel**; Benutzername und Passwort reichen nicht, weil Fernseher keine Cookies senden können.
- Der Fernseher muss die Adresse des Servers erreichen. `localhost` oder der Demo-Server funktionieren nicht.
- Der `-foss`-Build für Android hat kein Chromecast.

## Auf meinem Server fehlt etwas

Manche Funktionen brauchen ein neueres Stash (zum Beispiel Marker mit Ende, Studio-Favoriten oder Wiedergabestatistiken). StashTube blendet sie bei älteren Servern aus. Aktualisiere Stash, um sie zu bekommen.

## Immer noch nicht weiter?

Eröffne ein [Issue auf GitHub](https://github.com/Two-Play/StashTube/issues) mit der App-Version (*Einstellungen → Über*), deiner Plattform, deiner Stash-Version (*Einstellungen → Server*) und was passiert ist.
