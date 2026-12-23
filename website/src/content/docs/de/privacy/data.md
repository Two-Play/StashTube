---
title: Deine Daten
description: Was StashTube speichert, wo es das speichert und was es wohin sendet.
sidebar:
  order: 1
---

StashTube hat **kein Konto, keine Analyse, keine Werbung und keine eigenen Server**. Es spricht nur mit den Stash-Servern, die du hinzufügst.

## Was wohin geht

| Ziel | Was |
| --- | --- |
| **Dein Stash-Server** | GraphQL-Anfragen, Bilder, Streams; dein API-Schlüssel oder Sitzungs-Cookie; Wiedergabezähler, Fortsetzungspositionen, Bewertungen und Änderungen |
| **Dein Fernseher** | beim Streamen: die Stream-URL mit deinem API-Schlüssel |

Kein anderer Dienst sieht irgendetwas. (Wenn *Server-Aufgaben* deine Stash-Version mit dem neuesten Release vergleicht, fragt es deinen Server, der selbst nachsieht.)

## Was auf deinem Handy bleibt

- **Server-Adressen** und App-Einstellungen (in den Einstellungen der App)
- **API-Schlüssel, Passwörter, Zugangsdaten in Adressen und der PIN-Hash** im sicheren Speicher des Systems: Schlüsselbund unter iOS, Keystore unter Android
- **Später ansehen**, letzte Suchen und die Markierung „letzter Besuch“, pro Server
- **Zwischengespeicherte Bilder** (Vorschaubilder, Avatare), pro Server

Wenn du einen Server entfernst, werden seine Geheimnisse, Listen und zwischengespeicherten Bilder gelöscht.

Die Kamera wird nur benutzt, während du den QR-Code eines Servers scannst; es wird kein Bild gespeichert oder gesendet. Eine [Sicherung der Einstellungen](../../guide/settings/#sicherung) geht nur dorthin, wohin du sie im Teilen-Menü schickst.

## Zugangsdaten bleiben bei deinem Server

StashTube sendet deinen API-Schlüssel, dein Sitzungs-Cookie oder dein Passwort **nur an den eigenen Ursprung deines Servers** (Schema, Host und Port). Zeigt eine URL, die der Server liefert, oder eine Weiterleitung auf einen anderen Host, geht die Anfrage ohne Zugangsdaten raus. Siehe [Sicherheit](../security/).

## Von Haus aus diskret

- Die **Steuerung auf dem Sperrbildschirm** ist aus, damit Titel und Bilder dort nicht erscheinen.
- **Benachrichtigungen** sind aus. Eingeschaltet sagen sie nur „StashTube“ und sind auf dem Sperrbildschirm von Android verborgen.
- Die [App-Sperre, die Abdeckung im App-Umschalter und ein getarntes Symbol](../app-lock/) halten die App auf einem geteilten Handy privat.
