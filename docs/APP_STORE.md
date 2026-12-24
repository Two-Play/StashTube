# App Store: manuelle Schritte für 1.0.0

Stand 2026-12-23, geprüft gegen Apples Dokumentation (Links am Ende). TestFlight lädt die Pipeline hoch; die Einreichung in App Store Connect ist Handarbeit.

## Vor dem Einreichen klären

- [ ] **Kontaktangaben in der Datenschutzerklärung.** Sie nennt nur „Two-Play“ und GitHub (Issues, vertrauliche Meldung). Es fehlen Name der verantwortlichen Person, Anschrift und E-Mail; die DSGVO verlangt sie. Selbst ergänzen (`website/src/content/docs/privacy/data.md` und `de/`).
- [ ] **Website veröffentlichen.** Die neue Erklärung ist erst nach dem nächsten Pages-Lauf online (Release oder Workflow „Website“ von Hand). Vor dem Einreichen prüfen; die App verlinkt sie unter *Einstellungen → Über die App*.
- [ ] **Exportbestimmungen / Frankreich.** `Info.plist` setzt `ITSAppUsesNonExemptEncryption=false`. Die App bringt aber eigene Standard-Verschlüsselung mit (Mbed TLS in libmpv, TLS in Flutter). Apple verlangt dafür beim Vertrieb in Frankreich eine französische Erklärung. Entweder diese besorgen oder Frankreich vorerst abwählen.
- [ ] **Lizenzen.** AGPL-3.0 und die App-Store-Bedingungen vertragen sich nur, wenn alle Rechteinhaber zustimmen. Ein Commit stammt von einem externen Beitragenden (`a92305f`): Zustimmung einholen oder eine App-Store-Ausnahme zur Lizenz ergänzen. Auch die LGPL-Bibliotheken (mpv, FFmpeg) ansehen.
- [ ] **Apples Mails** zu den bisherigen Uploads und zum nächsten prüfen (ITMS-91053): Die media_kit-Frameworks (mpv, FFmpeg, Mbed TLS u. a.) nutzen `stat`, `mach_absolute_time` und `fstatfs`, haben aber kein eigenes Privacy-Manifest.

## Version 1.0.0

- [ ] Pull Request `develop` → `main` mit Label `release:stable`. Aus `1.0.0-beta.N` wird `1.0.0`; die Pipeline lädt den Build zu TestFlight hoch. Er ist zugleich das GitHub-Release.
- [ ] In App Store Connect die Version `1.0.0` anlegen und den **neuesten** Build wählen (auch die Beta-Uploads heißen 1.0.0; die Build-Nummer ist die Nummer des Release-Laufs).

## App-Informationen

- [ ] Name (max. 30 Zeichen), Untertitel, Primärsprache, Kategorie „Unterhaltung“.
- [ ] Beschreibung, Keywords (max. 100 Byte), Copyright („2026 Name“). In den Texten nicht wie ein Angebot von Stash oder YouTube auftreten; „Stash“ nur als Name der Server-Software.
- [ ] Support-URL: <https://two-play.github.io/StashTube/> (dort muss ein Kontakt leicht zu finden sein).
- [ ] Datenschutz-URL: <https://two-play.github.io/StashTube/privacy/data/> (deutsch: `/de/privacy/data/`), erst wenn die Kontaktangaben ergänzt und die Website veröffentlicht sind (siehe oben).
- [ ] Content Rights: Die App zeigt Inhalte vom Server der Nutzer; das Demo-Material ist Big Buck Bunny (CC BY 3.0).
- [ ] Preis „kostenlos“, Länder (siehe Frankreich).

## App Privacy (Fragebogen)

Google Cast bleibt in der App (Entscheidung vom 2026-12-23) und wird angegeben. Daten an den eigenen Server der Nutzer sind nach unserer Auslegung nicht „erhoben“ (der Entwickler hat keinen Zugriff).

1. „Do you or your third-party partners collect data from this app?“ → **Yes**.
2. Genau diese drei Datentypen ankreuzen, sonst nichts:

| Kategorie → Datentyp | Zwecke | Mit Identität verknüpft | Tracking |
| --- | --- | --- | --- |
| Identifiers → **Device ID** | Analytics | No | No |
| Usage Data → **Product Interaction** | Analytics, App Functionality | No | No |
| Diagnostics → **Other Diagnostic Data** | Analytics, App Functionality | No | No |

3. Datenschutz-URL: <https://two-play.github.io/StashTube/privacy/data/>.

**Quelle und Stand:** das Privacy-Manifest von `google-cast-sdk` 4.8.4 (`GoogleCast.framework/PrivacyInfo.xcprivacy`). Googles [Seite für iOS](https://developers.google.com/cast/docs/ios_sender/app_privacy) nennt selbst keine Datentypen, sondern verweist auf `NutritionLabel/NutritionLabel.txt` im SDK-Download. Das CocoaPods-Paket enthält die Datei nicht.

- [ ] Vor dem Einreichen das [SDK 4.8.4 bei Google](https://developers.google.com/cast/docs/ios_sender) herunterladen und `NutritionLabel.txt` mit der Tabelle vergleichen.
- [ ] Nach jedem Update des SDK neu prüfen.

## Altersfreigabe

- [ ] Fragebogen wahrheitsgemäß für die App selbst ausfüllen (sie liefert außer dem Demo-Film keine Inhalte; kein uneingeschränkter Webzugriff, keine Werbung, kein Chat). Manuell auf **18+** anheben ist möglich und hier ratsam.
- **Risiko:** Guideline 1.1.4 verbietet pornografische Apps, und „Unrated“ lässt sich nicht veröffentlichen. Screenshots, Texte und Demo müssen völlig jugendfrei sein (2.3.8).

## Screenshots

PNG oder JPG ohne Alphakanal, 1–10 je Größe, App in Benutzung. Nur Demo- oder Blender-Material.

- [ ] iPhone mit Dynamic Island, „medium“: 1206×2622 oder 1179×2556 (laut Apple Pflicht)
- [ ] iPhone mit Dynamic Island, „large“: 1320×2868, 1290×2796 oder 1260×2736 (mitliefern; Apples Seite ist hier uneinheitlich)
- [ ] iPad 13″: 2064×2752 oder 2048×2732 (Pflicht, die App läuft auf dem iPad)

## App-Review-Angaben

- [ ] Kontakt: Name, E-Mail, Telefon. Kein Login nötig („Sign-in required“ aus).
- [ ] Notizen (Englisch):

```text
StashTube is a client for Stash, open source media server software that users
host themselves. StashTube is an independent project and not affiliated with
Stash. The app provides no content and no accounts of its own.

To review without a server: on the first screen tap "Try the demo". It runs a
built-in demo server on the device with clips from Big Buck Bunny (Blender
Foundation, CC BY 3.0). Home, player, shorts, search, library, editing and
settings work in the demo. Casting needs a real server.

App Transport Security allows arbitrary loads because users connect to their
own servers, often over plain HTTP in the home network. The app asks before
using HTTP to a host outside the home network.

Background audio is used for background playback and picture-in-picture.
The alternate app icons are an optional privacy setting chosen by the user.
```

- **Risiken:** Die Tarn-Icons „Rechner“ und „Notizen“ können beanstandet werden (Ähnlichkeit mit Apples Apps, verborgene Funktion). Ein Demo-Modus statt Demo-Konto braucht laut 2.1(a) eigentlich Apples vorherige Zustimmung, wenn ein Konto nötig wäre; hier erklärt ihn die Notiz.

## EU: Händlerstatus (DSA)

- [ ] Unter *Business → Agreements → Compliance* **Händler oder Nicht-Händler** erklären; ohne Angabe keine Updates und keine Verbreitung in der EU. Bei „Händler“ werden Adresse (oder Postfach), Telefon und E-Mail auf der EU-Produktseite veröffentlicht. Eine kostenlose Hobby-App spricht für „Nicht-Händler“; Einnahmen (auch über den Spenden-Link, `.github/FUNDING.yml`) können das ändern. Das ist eine Rechtsfrage, die du entscheidest.

## Einreichen

- [ ] Build wählen → *Add for Review* → *Submit for Review*. Als Freigabe „manuell“ wählen, damit du den Veröffentlichungstermin bestimmst.

## Quellen

- [Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)
- [Datenschutz verwalten](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)
- [Altersfreigaben](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions)
- [Screenshot-Größen](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)
- [DSA-Händlerstatus](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements)
- [Exportbestimmungen](https://developer.apple.com/help/app-store-connect/reference/app-information/export-compliance-documentation-for-encryption)
- [Pflichtfelder](https://developer.apple.com/help/app-store-connect/reference/app-information/required-localizable-and-editable-properties)
- [Google Cast: App Privacy](https://developers.google.com/cast/docs/ios_sender/app_privacy)
