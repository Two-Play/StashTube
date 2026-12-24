---
title: Datenschutzerklärung
description: Die Datenschutzerklärung von StashTube. Was die App speichert, was sie wohin sendet, welche Dritten beteiligt sind und wie du deine Daten löschst.
sidebar:
  order: 1
---

Dies ist die Datenschutzerklärung der App StashTube für Android und iOS, eines Open-Source-Projekts, das [Two-Play](https://github.com/Two-Play/StashTube) auf GitHub veröffentlicht.

StashTube hat **kein Konto, keine Werbung, keine eigene Analyse und keine eigenen Server**. Die App sendet den Entwicklern keine Daten; nur Absturzberichte oder Feedback, die du über TestFlight oder einen App-Store freigibst, erreichen sie. Deine Bibliothek geht nur an die Stash-Server, die du hinzufügst. Ein Bestandteil eines Dritten, **Google Cast**, sendet Daten an Google, [siehe unten](#google-cast).

## Was wohin geht

| Ziel | Was |
| --- | --- |
| **Dein Stash-Server** | GraphQL-Anfragen, Bilder, Streams; dein API-Schlüssel oder Sitzungs-Cookie; Wiedergabezähler, Fortsetzungspositionen, Bewertungen und Änderungen |
| **Dein Fernseher** | beim Streamen: die Stream-URL mit deinem API-Schlüssel |
| **Google** | durch das Google Cast SDK: Nutzungs- und Diagnosedaten, siehe unten |

(Wenn *Server-Aufgaben* deine Stash-Version mit dem neuesten Release vergleicht, fragt es deinen Server, der selbst nachsieht.)

## Google Cast

Zum Streamen auf einen Chromecast enthält StashTube das Cast SDK von Google. Es startet mit der App, auch wenn du nie streamst, und Google erhebt darüber Daten. Die Entwickler von StashTube bekommen diese Daten nicht.

- **iOS:** eine Geräte-ID, Produktinteraktion (wie die Cast-Funktionen benutzt werden) und sonstige Diagnosedaten. Laut dem Privacy-Manifest des SDK sind die Daten nicht mit deiner Identität verknüpft und werden nicht zum Tracking benutzt. Google nutzt sie zur Analyse und, außer der Geräte-ID, für das Funktionieren.
- **Android:** Google beschreibt es als die Vorgänge des SDK mit Cast-Geräten (Suche und Sitzungen) samt Angaben zu Handy und App, anonym erhoben, um Cast zu messen und zu verbessern. Siehe [Googles Offenlegung](https://developers.google.com/cast/docs/android_sender/data_disclosure).

StashTube hat keinen Schalter, um diese Erhebung abzustellen. Die Android-Downloads auf `-foss.apk` und der F-Droid-Build enthalten kein Google Cast. Google verarbeitet die Daten nach [seiner Datenschutzerklärung](https://policies.google.com/privacy).

## Weitere Dritte

- **Links**, die du aus der App öffnest (diese Website, GitHub, ein Link in deiner Bibliothek), öffnen sich im Browser; dort gilt die Erklärung der jeweiligen Seite. Diese Website und die Downloads liegen bei GitHub.
- **App-Stores und TestFlight:** Apple bzw. Google wickeln Downloads ab, ebenso Absturzberichte oder Feedback, die du freigibst, nach ihren eigenen Erklärungen. Die Entwickler von StashTube können diese Berichte und das Feedback sehen.
- **AirPlay** (iOS) gehört zum System; der Fernseher bekommt die Stream-URL.

## Was auf deinem Handy bleibt

- **Server-Adressen** und App-Einstellungen (in den Einstellungen der App)
- **API-Schlüssel, Passwörter, Zugangsdaten in Adressen und der PIN-Hash** im sicheren Speicher des Systems: Schlüsselbund unter iOS, Keystore unter Android
- **Später ansehen**, letzte Suchen und die Markierung „letzter Besuch“, pro Server
- **Zwischengespeicherte Bilder** (Vorschaubilder, Avatare), pro Server

## Speicherdauer und Löschen

Daten auf deinem Handy bleiben, bis du sie entfernst:

- **Einen Server entfernen** (*Einstellungen → Server → Diesen Server entfernen*) löscht seine Geheimnisse, Listen und zwischengespeicherten Bilder.
- **Um alles zu entfernen**, schalte die App-Sperre aus (das löscht den PIN-Hash), entferne alle Server und lösche dann die App. Unter iOS können Einträge im Schlüsselbund das Löschen der App überstehen, deshalb in dieser Reihenfolge.
- **Gespeicherte oder geteilte Dateien** (Bilder, Sicherungen der Einstellungen) bleiben, wo du sie abgelegt hast.

Wiedergabezähler, Bewertungen und Änderungen liegen auf **deinem Stash-Server**; dort kannst du sie löschen. Was Google über Cast erhebt, liegt bei Google; StashTube kann darauf weder zugreifen noch es löschen.

Berechtigungen (Kamera, Fotos, Face ID, lokales Netzwerk, Mitteilungen) kannst du jederzeit in den Einstellungen des Handys entziehen.

## Kontakt

Fragen zum Datenschutz: Eröffne ein Issue im [GitHub-Repository](https://github.com/Two-Play/StashTube/issues/new/choose) (öffentlich) oder melde ein Sicherheits- oder Datenschutzproblem [vertraulich](https://github.com/Two-Play/StashTube/security/advisories/new).

Die Kamera wird nur benutzt, während du den QR-Code eines Servers scannst; es wird kein Bild gespeichert oder gesendet. Eine [Sicherung der Einstellungen](../../guide/settings/#sicherung) geht nur dorthin, wohin du sie im Teilen-Menü schickst.

## Zugangsdaten bleiben bei deinem Server

StashTube sendet deinen API-Schlüssel, dein Sitzungs-Cookie oder dein Passwort **nur an den eigenen Ursprung deines Servers** (Schema, Host und Port). Zeigt eine URL, die der Server liefert, oder eine Weiterleitung auf einen anderen Host, geht die Anfrage ohne Zugangsdaten raus. Siehe [Sicherheit](../security/).

## Von Haus aus diskret

- Die **Steuerung auf dem Sperrbildschirm** ist aus, damit Titel und Bilder dort nicht erscheinen.
- **Benachrichtigungen** sind aus. Eingeschaltet sagen sie nur „StashTube“ und sind auf dem Sperrbildschirm von Android verborgen.
- Die [App-Sperre, die Abdeckung im App-Umschalter und ein getarntes Symbol](../app-lock/) halten die App auf einem geteilten Handy privat.
