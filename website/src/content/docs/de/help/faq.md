---
title: FAQ
description: Häufige Fragen zu StashTube.
sidebar:
  order: 2
---

## Ist StashTube kostenlos?

Ja. Es ist freie Open-Source-Software unter der [AGPL-3.0](https://github.com/Two-Play/StashTube/blob/develop/LICENSE), ohne Werbung und ohne In-App-Käufe.

## Ist es eine offizielle Stash-App?

Nein. StashTube ist ein unabhängiges Projekt und gehört nicht zum Stash-Projekt und wird nicht von ihm unterstützt. „Stash“ bezeichnet nur die Server-Software, mit der es sich verbindet.

## Sammelt StashTube Daten?

StashTube selbst sendet den Entwicklern nichts (nur Berichte, die du über TestFlight oder einen App-Store freigibst, erreichen sie): Es gibt weder ein Konto noch einen Server von ihnen, und deine Bibliothek geht nur an deinen Server. Das enthaltene Google Cast SDK sendet allerdings Nutzungs- und Diagnosedaten an Google (unter iOS auch eine Geräte-ID). Siehe die [Datenschutzerklärung](../../privacy/data/#google-cast).

## Warum ist es nicht im App Store oder Play Store?

StashTube ist in der Beta. Unter Android bekommst du mit GitHub-Releases und Obtainium jedes Update sofort; unter iOS leisten TestFlight und AltStore dasselbe.

## Welche Stash-Versionen funktionieren?

Am besten eine aktuelle. Funktionen, deren Daten einem älteren Server fehlen, werden ausgeblendet, statt zu scheitern. Nach einem Stash-Update, das eine Datenbank-Migration braucht, bietet StashTube an, sie auszuführen.

## Kann ich es auf einem Tablet nutzen?

Ja. Auf Tablets und im Querformat nutzt StashTube eine Navigationsspalte, Listen mit mehreren Spalten und einen Player neben *Als Nächstes*.

## Funktioniert es offline?

Nein. StashTube streamt von deinem Server und lädt keine Videos herunter.

## Welche Sprachen gibt es?

Englisch und Deutsch. Übersetzungen sind willkommen; siehe [Mitmachen](../../developers/contributing/).
