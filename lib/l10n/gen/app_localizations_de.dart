// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'StashTube';

  @override
  String scenesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Szenen',
      one: '1 Szene',
    );
    return '$_temp0';
  }

  @override
  String imagesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Bilder',
      one: '1 Bild',
    );
    return '$_temp0';
  }

  @override
  String playsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben',
      one: '1 Wiedergabe',
      zero: 'Keine Wiedergaben',
    );
    return '$_temp0';
  }

  @override
  String savedServersCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gespeicherte Server',
      one: '1 gespeicherter Server',
    );
    return '$_temp0';
  }

  @override
  String subStudiosCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Unterstudios',
      one: '1 Unterstudio',
    );
    return '$_temp0';
  }

  @override
  String get timeUpcoming => 'demnächst';

  @override
  String get timeJustNow => 'gerade eben';

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Jahren',
      one: 'vor 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Monaten',
      one: 'vor 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Wochen',
      one: 'vor 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get libraryTitle => 'Bibliothek';

  @override
  String get librarySectionMenu => 'Wählen, was die Bibliothek zeigt';

  @override
  String get libraryMenuTipTitle => 'Mehr in deiner Bibliothek';

  @override
  String get libraryMenuTipBody =>
      'Tippe auf den Titel, um zwischen Szenen, Bildern, Galerien, Markern, Performern, Studios, Tags, Gruppen und deinen eigenen Listen zu wechseln.';

  @override
  String get libraryScenes => 'Szenen';

  @override
  String get libraryHistory => 'Verlauf';

  @override
  String get libraryWatchLater => 'Später ansehen';

  @override
  String get libraryGroups => 'Gruppen';

  @override
  String get libraryImages => 'Bilder';

  @override
  String get libraryGalleries => 'Galerien';

  @override
  String get libraryStats => 'Statistik';

  @override
  String get historyEmpty => 'Noch nichts angesehen';

  @override
  String get historyEmptyHint => 'Szenen, die du abspielst, erscheinen hier.';

  @override
  String get tabHome => 'Start';

  @override
  String get tabPerformers => 'Performer';

  @override
  String get tabStudios => 'Studios';

  @override
  String get tabSubscriptions => 'Favoriten';

  @override
  String get tabLibrary => 'Bibliothek';

  @override
  String get tabWatchLater => 'Später';

  @override
  String get tabTags => 'Tags';

  @override
  String get tabSearch => 'Suche';

  @override
  String get emptyDefault => 'Hier ist noch nichts';

  @override
  String get loading => 'Wird geladen';

  @override
  String get loadMoreFailed =>
      'Weitere konnten nicht geladen werden – zum Wiederholen tippen';

  @override
  String pageOf(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get pageLoadFailed =>
      'Die Seite konnte nicht geladen werden – nochmal versuchen';

  @override
  String get firstPage => 'Erste Seite';

  @override
  String get previousPage => 'Vorherige Seite';

  @override
  String get nextPage => 'Nächste Seite';

  @override
  String get lastPage => 'Letzte Seite';

  @override
  String get goToPage => 'Zu Seite springen';

  @override
  String pageRange(int count) {
    return '1–$count';
  }

  @override
  String get go => 'Los';

  @override
  String get listPaging => 'Lange Listen';

  @override
  String get pagingInfinite => 'Endlos scrollen';

  @override
  String get pagingPages => 'Seiten';

  @override
  String get channelUnknown => 'Unbekannt';

  @override
  String get sceneMenuPlay => 'Abspielen';

  @override
  String get sceneMoreOptions => 'Weitere Optionen';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '1 Sekunde',
    );
    return '$_temp0';
  }

  @override
  String starsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String watchedPercent(int percent) {
    return '$percent % gesehen';
  }

  @override
  String markerAt(String time) {
    return 'Marker bei $time';
  }

  @override
  String markerFromTo(String start, String end) {
    return 'Marker von $start bis $end';
  }

  @override
  String get watchLaterRemove => 'Aus „Später ansehen“ entfernen';

  @override
  String get watchLaterSave => 'Zu „Später ansehen“ hinzufügen';

  @override
  String get editDetails => 'Details bearbeiten';

  @override
  String goTo(String name) {
    return 'Zu $name';
  }

  @override
  String get scenesEmpty => 'Keine Szenen gefunden';

  @override
  String get homeEmptyTitle => 'Deine Bibliothek ist noch leer';

  @override
  String get homeEmptyHint =>
      'Stash muss deine Medienordner erst scannen, bevor hier Szenen erscheinen. Starte einen Scan in den Server-Aufgaben.';

  @override
  String get openServerTasks => 'Server-Aufgaben öffnen';

  @override
  String savedFilterConflict(String name, String criteria) {
    return 'Nicht gespeichert: „$name“ hat für $criteria schon eine eigene Einstellung, und ein gespeicherter Filter kann nur eine davon enthalten. Entferne deine oder ändere den Filter in Stash.';
  }

  @override
  String savedFilterUnsupported(String name, String criteria) {
    return '„$name“: nicht unterstützte Kriterien ignoriert ($criteria)';
  }

  @override
  String get filter => 'Filter';

  @override
  String get filterScenes => 'Szenen filtern';

  @override
  String get filterImages => 'Bilder filtern';

  @override
  String get filterTagsAllOf => 'Tags (alle)';

  @override
  String get searchTags => 'Tags suchen';

  @override
  String get minimumRating => 'Mindestbewertung';

  @override
  String get ratingAny => 'Alle';

  @override
  String get duration => 'Dauer';

  @override
  String get quality => 'Qualität';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get apply => 'Anwenden';

  @override
  String get errorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get playbackFailed => 'Video konnte nicht abgespielt werden';

  @override
  String get otherQuality => 'Andere Qualität';

  @override
  String get sortRecentlyAdded => 'Neu hinzugefügt';

  @override
  String get sortNewest => 'Neueste';

  @override
  String get sortShuffle => 'Zufällig';

  @override
  String get sortTopRated => 'Top bewertet';

  @override
  String get sortLongest => 'Längste';

  @override
  String get sortShortest => 'Kürzeste';

  @override
  String get sortMostPlayed => 'Meistgespielt';

  @override
  String get sortRecentlyWatched => 'Zuletzt angesehen';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String get sortGroupOrder => 'Reihenfolge der Gruppe';

  @override
  String get sortName => 'Name';

  @override
  String get sortMostScenes => 'Meiste Szenen';

  @override
  String get sortFavorites => 'Favoriten';

  @override
  String get sortFileName => 'Dateiname';

  @override
  String get sortMostImages => 'Meiste Bilder';

  @override
  String get durationAny => 'Beliebige Länge';

  @override
  String get durationShort => 'Unter 10 Min.';

  @override
  String get durationMedium => '10–30 Min.';

  @override
  String get durationLong => 'Über 30 Min.';

  @override
  String get resolutionAny => 'Beliebige Qualität';

  @override
  String galleriesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Galerien',
      one: '1 Galerie',
    );
    return '$_temp0';
  }

  @override
  String get galleriesEmpty => 'Noch keine Galerien';

  @override
  String get galleriesEmptyHint =>
      'Füge deiner Stash-Bibliothek Bildordner oder ZIP-Dateien hinzu.';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get groupsEmpty => 'Noch keine Gruppen';

  @override
  String get groupsEmptyHint => 'Gruppen brauchen Stash v0.27 oder neuer.';

  @override
  String groupLoadFailed(String error) {
    return 'Die Gruppe konnte nicht geladen werden: $error';
  }

  @override
  String get groupNoScenes => 'Diese Gruppe hat keine Szenen';

  @override
  String get addToGroup => 'Zu Gruppe hinzufügen…';

  @override
  String get addToGroupTitle => 'Zu Gruppe hinzufügen';

  @override
  String get searchGroups => 'Gruppen suchen';

  @override
  String get groupsNoMatch => 'Keine passenden Gruppen';

  @override
  String get newGroup => 'Neue Gruppe';

  @override
  String get groupName => 'Name der Gruppe';

  @override
  String addedToGroup(String group) {
    return 'Zu „$group“ hinzugefügt';
  }

  @override
  String removedFromGroup(String group) {
    return 'Aus „$group“ entfernt';
  }

  @override
  String groupUpdateFailed(String error) {
    return 'Die Gruppe konnte nicht geändert werden: $error';
  }

  @override
  String groupCreateFailed(String error) {
    return 'Die Gruppe konnte nicht angelegt werden: $error';
  }

  @override
  String get playAll => 'Alle abspielen';

  @override
  String get imagesEmpty => 'Noch keine Bilder';

  @override
  String get statsLibrary => 'Bibliothek';

  @override
  String get statsScenes => 'Szenen';

  @override
  String get statsImages => 'Bilder';

  @override
  String get statsGalleries => 'Galerien';

  @override
  String get statsPerformers => 'Performer';

  @override
  String get statsStudios => 'Studios';

  @override
  String get statsTags => 'Tags';

  @override
  String get statsStorage => 'Speicher';

  @override
  String get statsTotalSize => 'Gesamtgröße';

  @override
  String get statsAverageScene => 'Durchschnittliche Szene';

  @override
  String get statsWatching => 'Wiedergabe';

  @override
  String get statsPlays => 'Wiedergaben';

  @override
  String get statsWatchTime => 'Wiedergabezeit';

  @override
  String get statsScenesWatched => 'Angesehene Szenen';

  @override
  String get statsOCount => 'O-Zähler';

  @override
  String get statsWatchHistory => 'Wiedergabeverlauf';

  @override
  String get statsChartWeeks => '12 Wochen';

  @override
  String get statsChartDays => '30 Tage';

  @override
  String get statsPlaysPerWeek => 'Wiedergaben pro Woche';

  @override
  String get statsPlaysPerDay => 'Wiedergaben pro Tag';

  @override
  String get statsChartTotal => 'Gesamt';

  @override
  String get statsChartAverage => 'Durchschnitt';

  @override
  String statsAveragePerWeek(String average) {
    return '$average pro Woche';
  }

  @override
  String statsAveragePerDay(String average) {
    return '$average pro Tag';
  }

  @override
  String statsChartSummaryWeek(int count, String average) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben diese Woche, $average im Durchschnitt',
      one: '1 Wiedergabe diese Woche, $average im Durchschnitt',
    );
    return '$_temp0';
  }

  @override
  String statsChartSummaryDay(int count, String average) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben heute, $average im Durchschnitt',
      one: '1 Wiedergabe heute, $average im Durchschnitt',
    );
    return '$_temp0';
  }

  @override
  String statsChartWeekOf(String date) {
    return 'Woche ab $date';
  }

  @override
  String statsChartBar(String period, String plays) {
    return '$period: $plays';
  }

  @override
  String get statsChartEmpty => 'Keine Wiedergaben in diesem Zeitraum';

  @override
  String get statsChartPlaysNote =>
      'Stash speichert die Wiedergabezeit pro Szene, nicht pro Wiedergabe, daher zählt das Diagramm Wiedergaben.';

  @override
  String statsChartTruncated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Basiert auf den $countString zuletzt angesehenen Szenen.';
  }

  @override
  String get watchLaterEmpty => 'Noch nichts gespeichert';

  @override
  String get watchLaterEmptyHint =>
      'Tippe bei einer Szene auf „Später“, um sie danach anzusehen.';

  @override
  String get watchLaterDeviceOnly =>
      'Nur auf diesem Gerät gespeichert, nicht auf dem Server.';

  @override
  String favoriteUpdateFailed(String error) {
    return 'Favorit konnte nicht geändert werden: $error';
  }

  @override
  String get favorited => 'Favorit';

  @override
  String get favorite => 'Favorisieren';

  @override
  String get favoriteRemove => 'Aus Favoriten entfernen';

  @override
  String get favoriteAdd => 'Zu Favoriten hinzufügen';

  @override
  String ageYears(int age) {
    return '$age Jahre';
  }

  @override
  String get performersTitle => 'Performer';

  @override
  String get performersEmpty => 'Keine Performer gefunden';

  @override
  String partOf(String name) {
    return 'Teil von $name';
  }

  @override
  String get includeSubStudios => 'Unterstudios einbeziehen';

  @override
  String get subStudios => 'Unterstudios';

  @override
  String get studiosTitle => 'Studios';

  @override
  String get studiosEmpty => 'Noch keine Studios';

  @override
  String get studiosEmptyHint =>
      'Studios erscheinen hier, sobald Szenen in Stash eines haben.';

  @override
  String get newPerformer => 'Neuer Darsteller';

  @override
  String get newStudio => 'Neues Studio';

  @override
  String get newTag => 'Neuer Tag';

  @override
  String get name => 'Name';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get create => 'Erstellen';

  @override
  String tagCreateFailed(String error) {
    return 'Tag konnte nicht erstellt werden: $error';
  }

  @override
  String tagsSaveFailed(String error) {
    return 'Tags konnten nicht gespeichert werden: $error';
  }

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsEmpty => 'Noch keine Tags';

  @override
  String get tagAddOrCreate => 'Tag hinzufügen oder erstellen';

  @override
  String tagCreate(String name) {
    return '#$name erstellen';
  }

  @override
  String get tagsSave => 'Tags speichern';

  @override
  String get tagsEmptyHint => 'Erstelle einen mit „Neuer Tag“.';

  @override
  String get search => 'Suche';

  @override
  String get continueWatching => 'Weiterschauen';

  @override
  String get newFromFavorites => 'Neu von Favoriten';

  @override
  String get subscriptionsEmpty => 'Noch keine Favoriten';

  @override
  String get subscriptionsEmptyHint =>
      'Markiere Darsteller als Favoriten, um hier ihre neuesten Szenen zu sehen.';

  @override
  String performerHasNewScenes(String name) {
    return '$name, neue Szenen';
  }

  @override
  String get subscriptionsAll => 'Alle';

  @override
  String get subscriptionsAllLabel => 'Alle Favoriten';

  @override
  String get subscriptionsLatest => 'Neueste Videos deiner Favoriten';

  @override
  String get scrollToTop => 'Nach oben';

  @override
  String get scrollToTopSetting => '„Nach oben“-Button';

  @override
  String get scrollToTopSettingSubtitle =>
      'Zeigt in langen Listen eine Taste, um zum Anfang zurückzuspringen';

  @override
  String get subscriptionsShowAll => 'Alle zeigen';

  @override
  String get subscriptionsViewChannel => 'Kanal ansehen';

  @override
  String subscriptionsPerformerEmpty(String name) {
    return 'Noch keine Videos mit $name';
  }

  @override
  String get subscriptionsSelectHint =>
      'Tippen zeigt nur ihre Videos, Halten öffnet den Kanal';

  @override
  String newSinceLastVisit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Videos seit deinem letzten Besuch',
      one: '1 neues Video seit deinem letzten Besuch',
    );
    return '$_temp0';
  }

  @override
  String get newSinceLastVisitTitle => 'Neu seit deinem letzten Besuch';

  @override
  String get newSinceLastVisitEmpty =>
      'Nichts Neues seit deinem letzten Besuch';

  @override
  String get randomScene => 'Zufällige Szene abspielen';

  @override
  String get randomSceneNone => 'Es gibt keine Szenen zur Auswahl';

  @override
  String get searchHint => 'Stash durchsuchen';

  @override
  String searchNoScenes(String term) {
    return 'Keine Szenen zu „$term“';
  }

  @override
  String get searchNoScenesHint =>
      'Versuche andere Wörter oder prüfe die Schreibweise.';

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get clear => 'Leeren';

  @override
  String get remove => 'Entfernen';

  @override
  String get popularTags => 'Beliebte Tags';

  @override
  String get seeAll => 'Alle anzeigen';

  @override
  String get searchIntro =>
      'Szenen, Bilder, Galerien, Performer und Studios durchsuchen';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get addServerTitle => 'Einen Server hinzufügen';

  @override
  String get connectToStash => 'Mit Stash verbinden';

  @override
  String get loginIntro =>
      'Gib die Adresse deines Stash-Servers ein, z. B. 192.168.1.10. Ohne Port wird auch Stashs Standard-Port 9999 probiert.';

  @override
  String get savedServers => 'Gespeicherte Server';

  @override
  String get orAddAnotherServer => 'Oder einen weiteren Server hinzufügen';

  @override
  String get nameOptional => 'Name (optional)';

  @override
  String get nameHint => 'z. B. Zuhause';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverUrlInvalid => 'Gib eine gültige http(s)-URL ein';

  @override
  String get apiKeyOptional => 'API-Schlüssel (optional)';

  @override
  String get signInWithPasswordHint =>
      'Statt mit API-Schlüssel. Zum Streamen auf einen Fernseher braucht es den API-Schlüssel.';

  @override
  String get username => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get loginIncomplete => 'Benutzername und Passwort eingeben.';

  @override
  String get apiKeyRequired => 'API-Schlüssel eingeben.';

  @override
  String get loginAuthTitle => 'Dieser Server verlangt eine Anmeldung';

  @override
  String loginAuthServer(String name, String host) {
    return '$name · $host';
  }

  @override
  String get loginAuthIntro =>
      'Melde dich mit einem API-Schlüssel oder mit deinem Stash-Benutzernamen und Passwort an.';

  @override
  String get loginMethodPassword => 'Benutzername & Passwort';

  @override
  String get apiKeyWhere =>
      'Du findest ihn in Stash unter Settings → Security → API Key.';

  @override
  String get signIn => 'Anmelden';

  @override
  String get changeServerAddress => 'Adresse ändern';

  @override
  String get connect => 'Verbinden';

  @override
  String get tryDemo => 'Demo ausprobieren';

  @override
  String get tryDemoHint =>
      'Kein Stash-Server zur Hand? Probier die App mit Beispielvideos aus Big Buck Bunny aus, dem Open Movie der Blender Foundation (CC BY 3.0).';

  @override
  String get demoServerName => 'Demo';

  @override
  String removeServerTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String get removeServerBody =>
      'URL und API-Schlüssel, die „Später ansehen“-Liste und der Suchverlauf werden von diesem Gerät entfernt.';

  @override
  String get servers => 'Server';

  @override
  String get serverOptions => 'Server-Optionen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get renameServer => 'Server umbenennen';

  @override
  String get save => 'Speichern';

  @override
  String get castDevice => 'Cast-Gerät';

  @override
  String get cast => 'Streamen';

  @override
  String castingTo(String device) {
    return 'Wird auf $device gestreamt';
  }

  @override
  String get stopCasting => 'Streamen beenden';

  @override
  String get castTo => 'Streamen auf';

  @override
  String get castSearching => 'Suche nach Geräten…';

  @override
  String get castSearchingHint =>
      'Chromecast und Telefon müssen im selben WLAN sein.';

  @override
  String castConnectFailed(String device, String error) {
    return 'Verbindung zu $device fehlgeschlagen: $error';
  }

  @override
  String castPlayFailed(String device, String error) {
    return 'Wiedergabe auf $device fehlgeschlagen: $error';
  }

  @override
  String get backToPreviousVideo => 'Zurück zum vorherigen Video';

  @override
  String get forwardToNextVideo => 'Weiter zum nächsten Video';

  @override
  String get minimize => 'Minimieren';

  @override
  String get back10 => '10 s zurück';

  @override
  String get forward10 => '10 s vor';

  @override
  String seekForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden vor',
      one: '1 Sekunde vor',
    );
    return '$_temp0';
  }

  @override
  String seekBackSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden zurück',
      one: '1 Sekunde zurück',
    );
    return '$_temp0';
  }

  @override
  String get seekBar => 'Zeitleiste';

  @override
  String seekBarValue(String position, String duration) {
    return '$position von $duration';
  }

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Abspielen';

  @override
  String get previousScene => 'Vorherige Szene';

  @override
  String get nextScene => 'Nächste Szene';

  @override
  String get navBarTitle => 'Navigationsleiste';

  @override
  String navBarIntro(int max) {
    return 'Wähle bis zu $max Tabs und ziehe sie in die gewünschte Reihenfolge. Der erste Tab öffnet sich beim Start.';
  }

  @override
  String get navBarAlwaysShown => 'Immer sichtbar';

  @override
  String navBarAtLeast(int count) {
    return 'Mindestens $count Tabs';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionServer => 'Server';

  @override
  String stashVersion(String version) {
    return 'Stash $version';
  }

  @override
  String get unknownVersion => 'unbekannte Version';

  @override
  String get notReachable => 'Nicht erreichbar';

  @override
  String get checking => 'Wird geprüft…';

  @override
  String get switchServer => 'Server wechseln';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get notSet => 'Nicht gesetzt';

  @override
  String get isSet => 'Gesetzt';

  @override
  String get serverAccess => 'API-Schlüssel oder Login';

  @override
  String signedInAs(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String accentColorLabel(String name) {
    return 'Akzentfarbe $name';
  }

  @override
  String get colorRed => 'Rot';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Lila';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorTeal => 'Petrol';

  @override
  String get colorGreen => 'Grün';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorAmber => 'Bernstein';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get sectionPlayback => 'Wiedergabe';

  @override
  String get preferredQuality => 'Bevorzugte Qualität';

  @override
  String get qualityOriginal => 'Original';

  @override
  String get preferredQualityHint =>
      'Gilt, wenn eine Szene sie anbietet, sonst die nächstniedrigere. Kleinere Videos laufen als Originaldatei. Ändert sich auch über HD im Player.';

  @override
  String qualitySummary(String quality) {
    return 'Qualität: $quality';
  }

  @override
  String get sectionPrivacy => 'Privatsphäre & Sicherheit';

  @override
  String get removeThisServer => 'Diesen Server entfernen';

  @override
  String get lockImmediately => 'Sofort';

  @override
  String lockAfterMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nach $count Minuten',
      one: 'Nach 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get appLock => 'App-Sperre';

  @override
  String get appLockSubtitle => 'Beim Öffnen der App nach einer PIN fragen';

  @override
  String get appLockOnSummary => 'App-Sperre an';

  @override
  String get appLockOffSummary => 'App-Sperre aus';

  @override
  String get unlockBiometric => 'Mit Face ID / Fingerabdruck entsperren';

  @override
  String get lockNow => 'Sperren';

  @override
  String get changePin => 'PIN ändern';

  @override
  String get hideInSwitcher => 'Im App-Umschalter verbergen';

  @override
  String get hideInSwitcherSubtitle =>
      'Verdeckt die App in der Übersicht der letzten Apps. Auf Android werden auch Screenshots blockiert.';

  @override
  String get appIcon => 'App-Symbol';

  @override
  String get appIconHint =>
      'Auf Android ändert sich auch der Name auf dem Startbildschirm, und der Launcher braucht evtl. einen Moment. Auf iOS ändert sich nur das Symbol, und das System zeigt eine Bestätigung.';

  @override
  String appIconFailed(String error) {
    return 'Das Symbol konnte nicht geändert werden: $error';
  }

  @override
  String get appIconStash => 'StashTube';

  @override
  String get appIconNotes => 'Notizen';

  @override
  String get appIconCalculator => 'Rechner';

  @override
  String get unlockReason => 'StashTube entsperren';

  @override
  String get enterPin => 'PIN eingeben';

  @override
  String get choosePin => 'PIN festlegen';

  @override
  String get repeatPin => 'PIN wiederholen';

  @override
  String get enterYourPin => 'Gib deine PIN ein';

  @override
  String get streamOriginal => 'Originaldatei';

  @override
  String get streamAdaptive => 'Adaptives Streaming';

  @override
  String get streamTranscoded => 'Transkodiert – Spulen evtl. eingeschränkt';

  @override
  String get noAlternativeStreams => 'Keine alternativen Streams verfügbar';

  @override
  String get streamsLoadFailed => 'Streams konnten nicht geladen werden';

  @override
  String get chapters => 'Marker';

  @override
  String get close => 'Schließen';

  @override
  String get upNextEmpty => 'Hier gibt es sonst nichts zu sehen';

  @override
  String moreFrom(String name) {
    return 'Mehr von $name';
  }

  @override
  String get upNext => 'Als Nächstes';

  @override
  String queuePosition(int position, int count) {
    return '$position / $count';
  }

  @override
  String queuePositionSemantics(int position, int count) {
    return 'Szene $position von $count';
  }

  @override
  String get addTags => 'Tags hinzufügen';

  @override
  String get editTags => 'Tags bearbeiten';

  @override
  String get showMore => '...mehr';

  @override
  String moreTags(int count) {
    return '+$count';
  }

  @override
  String moreTagsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Tags',
      one: '1 weiterer Tag',
    );
    return '$_temp0';
  }

  @override
  String get showDescription => 'Beschreibung anzeigen';

  @override
  String get sceneDescription => 'Beschreibung';

  @override
  String get noDescription => 'Keine Beschreibung';

  @override
  String saveFailed(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String get removeRating => 'Bewertung entfernen';

  @override
  String get rateScene => 'Bewerten';

  @override
  String get rateThisPerformer => 'Darsteller bewerten';

  @override
  String get rateThisStudio => 'Studio bewerten';

  @override
  String get rateThisScene => 'Szene bewerten';

  @override
  String ratingButtonSemantics(String rating) {
    return 'Bewertung: $rating';
  }

  @override
  String rateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mit $count Sternen bewerten',
      one: 'Mit 1 Stern bewerten',
    );
    return '$_temp0';
  }

  @override
  String get ratingLabel => 'Bewertung';

  @override
  String ratingValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count von 5 Sternen',
      one: '1 von 5 Sternen',
      zero: 'Keine Bewertung',
    );
    return '$_temp0';
  }

  @override
  String get addO => 'O hinzufügen';

  @override
  String oCountValue(int count) {
    return 'O-Zähler: $count';
  }

  @override
  String oCounterLabel(int count) {
    return 'O · $count';
  }

  @override
  String oCounterSemantics(int count) {
    return 'O-Zähler: $count';
  }

  @override
  String get oCounterTitle => 'O-Zähler';

  @override
  String get removeO => 'Ein O entfernen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get editSceneDetails => 'Szenendetails bearbeiten';

  @override
  String get marker => 'Marker';

  @override
  String get addMarkerHere => 'Marker an der aktuellen Position setzen';

  @override
  String markerAdded(String time) {
    return 'Marker bei $time gesetzt';
  }

  @override
  String markerAddFailed(String error) {
    return 'Marker konnte nicht gesetzt werden: $error';
  }

  @override
  String addMarkerAt(String time) {
    return 'Marker bei $time setzen';
  }

  @override
  String get titleOptional => 'Titel (optional)';

  @override
  String get primaryTagRequired => 'Haupt-Tag (erforderlich)';

  @override
  String get addMarker => 'Marker setzen';

  @override
  String markerRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String markerRangeWithLength(String range, String length) {
    return '$range · $length';
  }

  @override
  String get markerEndOptional => 'Ende (optional)';

  @override
  String get markerEndSet => 'Ende auf aktuelle Position setzen';

  @override
  String get markerEndEarlier => 'Ende 5 Sekunden früher';

  @override
  String get markerEndLater => 'Ende 5 Sekunden später';

  @override
  String get markerEndClear => 'Ende entfernen';

  @override
  String get markerEndInvalid => 'Das Ende muss nach dem Start liegen.';

  @override
  String get saved => 'Gespeichert';

  @override
  String get later => 'Später';

  @override
  String get exitFullscreen => 'Vollbild beenden';

  @override
  String get fullscreen => 'Vollbild';

  @override
  String get subtitles => 'Untertitel';

  @override
  String get subtitlesOff => 'Aus';

  @override
  String get captionUnknownLanguage => 'Unbekannte Sprache';

  @override
  String get clearField => 'Leeren';

  @override
  String get searchStudios => 'Studios suchen';

  @override
  String get searchPerformers => 'Performer suchen';

  @override
  String get searchImages => 'Bilder suchen';

  @override
  String get imagesNoMatch =>
      'Keine Bilder passen zur Suche oder zu den Filtern.';

  @override
  String get done => 'Fertig';

  @override
  String get editScene => 'Szene bearbeiten';

  @override
  String get fieldCover => 'Cover';

  @override
  String get fieldTitle => 'Titel';

  @override
  String get fieldDetails => 'Details';

  @override
  String get fieldDate => 'Datum';

  @override
  String get fieldStudio => 'Studio';

  @override
  String get fieldPerformers => 'Performer';

  @override
  String get organized => 'Organisiert';

  @override
  String get organizedSubtitle => 'Metadaten sind vollständig';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderTransFemale => 'Trans weiblich';

  @override
  String get genderTransMale => 'Trans männlich';

  @override
  String get genderIntersex => 'Intergeschlechtlich';

  @override
  String get genderNonBinary => 'Nichtbinär';

  @override
  String get nameRequired => 'Ein Name ist erforderlich';

  @override
  String get editPerformer => 'Performer bearbeiten';

  @override
  String get fieldImage => 'Bild';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldDisambiguation => 'Unterscheidung';

  @override
  String get fieldGender => 'Geschlecht';

  @override
  String get fieldBirthdate => 'Geburtsdatum';

  @override
  String get fieldCountryCode => 'Ländercode';

  @override
  String get countryCodeHint => 'z. B. DE';

  @override
  String get editStudio => 'Studio bearbeiten';

  @override
  String get fieldLogo => 'Logo';

  @override
  String get fieldParentStudio => 'Übergeordnetes Studio';

  @override
  String get studioOwnParent =>
      'Ein Studio kann nicht sein eigenes übergeordnetes Studio sein';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get editTag => 'Tag bearbeiten';

  @override
  String get fieldDescription => 'Beschreibung';

  @override
  String get editGallery => 'Galerie bearbeiten';

  @override
  String get invalidUrl => 'Das ist keine gültige URL';

  @override
  String get choosePhoto => 'Foto auswählen';

  @override
  String get fromUrl => 'Von URL';

  @override
  String get keepCurrentImage => 'Aktuelles Bild behalten';

  @override
  String get imageFromUrl => 'Bild von URL';

  @override
  String get use => 'Verwenden';

  @override
  String get enterFullUrl => 'Gib eine vollständige URL ein, z. B. https://…';

  @override
  String get urls => 'URLs';

  @override
  String get removeUrl => 'URL entfernen';

  @override
  String get addUrl => 'URL hinzufügen';

  @override
  String errorUnreachable(String detail) {
    return 'Server nicht erreichbar: $detail';
  }

  @override
  String get connectionLostTitle => 'Server nicht erreichbar';

  @override
  String connectionLostBody(String server) {
    return '$server antwortet nicht. Bist du außerhalb deines Heimnetzes?';
  }

  @override
  String get errorUnauthorized =>
      'Nicht berechtigt – prüfe API-Schlüssel oder Login.';

  @override
  String get errorInvalidCredentials =>
      'Benutzername oder Passwort ist falsch.';

  @override
  String errorNotReady(String status) {
    return 'Der Server ist erreichbar, aber nicht bereit (Status: $status).';
  }

  @override
  String get errorNotFound => 'Nicht gefunden.';

  @override
  String get errorNotSaved => 'Es wurde nichts gespeichert.';

  @override
  String get errorLocalNetworkDenied =>
      'StashTube kann dein lokales Netzwerk nicht erreichen. Erlaube es unter Einstellungen → Datenschutz & Sicherheit → Lokales Netzwerk → StashTube.';

  @override
  String get errorLocalNetworkTitle => 'Kein Zugriff aufs lokale Netzwerk';

  @override
  String get errorUnreachableTitle => 'Server nicht erreichbar';

  @override
  String get errorUnreachableHint =>
      'Prüfe, ob der Server läuft und du in seinem Netzwerk oder mit deinem VPN verbunden bist.';

  @override
  String get errorUnauthorizedTitle => 'Zugriff verweigert';

  @override
  String get errorUnauthorizedHint =>
      'Der Server hat API-Schlüssel oder Login nicht angenommen. Prüfe sie in den Servereinstellungen.';

  @override
  String get errorInvalidCredentialsTitle => 'Anmeldung fehlgeschlagen';

  @override
  String get errorNotReadyTitle => 'Server nicht bereit';

  @override
  String get errorNotReadyHint =>
      'Der Server läuft, ist aber noch nicht eingerichtet. Schließe die Einrichtung in der Weboberfläche von Stash ab.';

  @override
  String get errorNotFoundTitle => 'Nicht gefunden';

  @override
  String get errorNotFoundHint =>
      'Vielleicht wurde es auf dem Server gelöscht oder verschoben.';

  @override
  String get errorServerHint =>
      'Der Server hat einen Fehler gemeldet. Die Details helfen vielleicht weiter.';

  @override
  String get errorUnexpectedHint =>
      'Etwas Unerwartetes ist passiert. Versuche es erneut oder sieh dir die Details an.';

  @override
  String get errorShowDetails => 'Details';

  @override
  String get errorHideDetails => 'Details ausblenden';

  @override
  String navBarCount(int count, int max) {
    return '$count von $max Tabs gewählt';
  }

  @override
  String get fileInfo => 'Dateiinfos';

  @override
  String fileInfoFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateiinfos ($count Dateien)',
      one: 'Dateiinfos',
    );
    return '$_temp0';
  }

  @override
  String get fileName => 'Datei';

  @override
  String get filePath => 'Pfad';

  @override
  String get fileSize => 'Größe';

  @override
  String get fileFormat => 'Format';

  @override
  String get fileResolution => 'Auflösung';

  @override
  String get fileDuration => 'Dauer';

  @override
  String get fileVideoCodec => 'Video-Codec';

  @override
  String get fileAudioCodec => 'Audio-Codec';

  @override
  String get fileFrameRate => 'Bildrate';

  @override
  String get fileBitRate => 'Bitrate';

  @override
  String get fileModified => 'Geändert';

  @override
  String imageVideoLabel(String title, String duration) {
    return 'Video: $title, $duration';
  }

  @override
  String get imageVideoMute => 'Stumm';

  @override
  String get imageVideoUnmute => 'Ton an';

  @override
  String get imageVideoPlay => 'Abspielen';

  @override
  String get imageVideoPause => 'Pause';

  @override
  String get imagesPlayAsShorts => 'Als Shorts abspielen';

  @override
  String get imagesClips => 'Clips';

  @override
  String get imageInfo => 'Bildinfo';

  @override
  String get imagePhotographer => 'Fotograf';

  @override
  String get imageDimensions => 'Abmessungen';

  @override
  String get imageOCounter => 'O-Zähler';

  @override
  String get imageTags => 'Tags';

  @override
  String get imageGalleries => 'Galerien';

  @override
  String get imageCreated => 'Hinzugefügt';

  @override
  String get imageUpdated => 'Aktualisiert';

  @override
  String get copyPath => 'Pfad kopieren';

  @override
  String get pathCopied => 'Pfad kopiert';

  @override
  String framesPerSecond(String fps) {
    return '$fps fps';
  }

  @override
  String megabitsPerSecond(String rate) {
    return '$rate Mbit/s';
  }

  @override
  String get tabShorts => 'Shorts';

  @override
  String get shortsSettings => 'Shorts-Einstellungen';

  @override
  String get shortsTags => 'Bevorzugte Tags';

  @override
  String get shortsTagsHint =>
      'Videos mit einem dieser Tags kommen häufiger vor.';

  @override
  String get shortsOnlyTags => 'Nur diese Tags';

  @override
  String get shortsOnlyTagsHint => 'Videos ohne einen der Tags weglassen';

  @override
  String get shortsModeShorts => 'Shorts';

  @override
  String get shortsModeLoops => 'Loops';

  @override
  String get shortsModeSemantics => 'Shorts oder Loops';

  @override
  String get shortsLoopsHint =>
      'Loops spielen Szenenmarker, jeder für sich in Schleife; die Tags und „Nur Hochkant“ gelten für sie, die Länge nicht.';

  @override
  String get shortsMaxLength => 'Maximale Länge';

  @override
  String get shortsLengthOneMinute => 'Bis 1 Min.';

  @override
  String get shortsLengthThreeMinutes => 'Bis 3 Min.';

  @override
  String get shortsLengthTenMinutes => 'Bis 10 Min.';

  @override
  String get shortsMaxLengthHint =>
      'Nur für Videos: Ein Marker spielt seine markierte Stelle.';

  @override
  String get shortsPortraitOnly => 'Nur Hochkant-Videos';

  @override
  String shortMarkerSemantics(String title) {
    return 'Marker: $title';
  }

  @override
  String get shortsEmpty => 'Keine Shorts gefunden';

  @override
  String get shortsEmptyHint =>
      'Shorts sind kurze Hochkant-Videos. Versuche eine längere Maximallänge oder andere Tags.';

  @override
  String get shortsFullVideo => 'Ganzes Video';

  @override
  String get sectionSceneCards => 'Videokarten';

  @override
  String get sectionPreviewsCards => 'Vorschauen & Karten';

  @override
  String get cardChannel => 'Kanal auf den Karten';

  @override
  String get cardChannelStudio => 'Studio';

  @override
  String get cardChannelPerformers => 'Performer';

  @override
  String get thumbnailFit => 'Vorschaubilder';

  @override
  String get thumbnailFitWhole => 'Ganz zeigen';

  @override
  String get thumbnailFitFill => 'Füllen (zuschneiden)';

  @override
  String get cardShowPlays => 'Wiedergaben anzeigen';

  @override
  String get cardShowRating => 'Bewertung anzeigen';

  @override
  String get shortsRate => 'Bewerten';

  @override
  String get mute => 'Ton aus';

  @override
  String get unmute => 'Ton an';

  @override
  String get moreActions => 'Mehr';

  @override
  String get fastForward2x => '2× Tempo';

  @override
  String get gestureTipsTitle => 'Gesten im Player';

  @override
  String gestureTipDoubleTap(int seconds) {
    return 'Links oder rechts doppeltippen: $seconds s zurück/vor, weitertippen springt weiter';
  }

  @override
  String get gestureTipHold => 'Halten: 2× Tempo';

  @override
  String get gestureTipPinch => 'Mit zwei Fingern spreizen: Zoom';

  @override
  String get gestureTipSwipeDown => 'Nach unten wischen: minimieren';

  @override
  String get gestureTipsDone => 'Verstanden';

  @override
  String get showGestureTipsAgain => 'Gesten-Tipps erneut zeigen';

  @override
  String get showGestureTipsAgainSubtitle =>
      'Wenn die Player-Steuerung das nächste Mal erscheint';

  @override
  String get sectionDoubleTapSeek => 'Doppeltippen zum Spulen';

  @override
  String get doubleTapSeek => 'Spulen per Doppeltippen';

  @override
  String get doubleTapSeekSubtitle =>
      'Links oder rechts auf das Video doppeltippen. Aus: Ein Tippen zeigt die Steuerung sofort.';

  @override
  String get seekStep => 'Sprungweite';

  @override
  String get seekCumulative => 'Weitertippen springt immer weiter';

  @override
  String seekSequenceExample(String totals) {
    return 'Insgesamt: $totals s …';
  }

  @override
  String get lockTouch => 'Bildschirm sperren';

  @override
  String get touchLocked => 'Bildschirm gesperrt';

  @override
  String get holdToUnlock => 'Zum Entsperren halten';

  @override
  String get unlockTouch => 'Entsperren';

  @override
  String get unknownStudio => 'Unbekanntes Studio';

  @override
  String get unknownPerformer => 'Unbekannter Performer';

  @override
  String get playbackSpeed => 'Wiedergabetempo';

  @override
  String get speedNormal => 'Normal';

  @override
  String get zoomOriginal => 'Original';

  @override
  String get zoomFill => 'Füllen';

  @override
  String speedValue(double rate) {
    final intl.NumberFormat rateNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rateString = rateNumberFormat.format(rate);

    return '$rateString×';
  }

  @override
  String get editServer => 'Server bearbeiten';

  @override
  String get statsAndServer => 'Statistik & Server';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get airPlayHint => 'Apple TV und AirPlay-Fernseher';

  @override
  String get moreViews => 'Weitere Ansichten';

  @override
  String get tabYou => 'Du';

  @override
  String get colorStashTube => 'StashTube';

  @override
  String get searchScenes => 'Szenen suchen';

  @override
  String get searchGalleries => 'Galerien suchen';

  @override
  String searchNoResults(String term) {
    return 'Nichts gefunden zu „$term“';
  }

  @override
  String searchFor(String text) {
    return 'Nach $text suchen';
  }

  @override
  String get searchFillIn => 'Übernehmen';

  @override
  String searchFillInText(String text) {
    return '$text übernehmen';
  }

  @override
  String searchRemoveFromHistory(String text) {
    return '$text aus den letzten Suchen entfernen';
  }

  @override
  String get searchGoTo => 'Direkt zu';

  @override
  String get searchOtherAreas => 'In anderen Bereichen suchen';

  @override
  String get searchClearFilters => 'Filter zurücksetzen';

  @override
  String get searchFiltersActiveHint =>
      'Aktive Filter blenden womöglich Treffer aus.';

  @override
  String get pictureInPicture => 'Bild-in-Bild';

  @override
  String get pipUnavailable =>
      'Bild-in-Bild ist für dieses Video nicht verfügbar.';

  @override
  String get autoPip => 'Bild-in-Bild beim Verlassen der App';

  @override
  String get autoPipSubtitle =>
      'Ein laufendes Video spielt in einem kleinen Fenster weiter.';

  @override
  String get backgroundPlayback => 'Hintergrundwiedergabe';

  @override
  String get backgroundPlaybackSubtitle =>
      'Der Ton läuft weiter, während die App im Hintergrund ist.';

  @override
  String nextVideoIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '1 Sekunde',
    );
    return 'Nächstes Video in $_temp0';
  }

  @override
  String get playNow => 'Jetzt abspielen';

  @override
  String get saveStill => 'Aktuelles Bild speichern';

  @override
  String get stillSaved => 'Bild in den Fotos gespeichert.';

  @override
  String get stillNotSaved => 'Das Bild konnte nicht gespeichert werden.';

  @override
  String get bufferFully => 'Vor dem Abspielen vollständig puffern';

  @override
  String get bufferFullySubtitle =>
      'Die Wiedergabe startet, sobald das ganze Video geladen ist. Braucht bei langen Videos Speicher und Zeit; die Play-Taste startet früher.';

  @override
  String performerShorts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Shorts',
      one: '1 Short',
    );
    return '$_temp0';
  }

  @override
  String get channelTabVideos => 'Videos';

  @override
  String get channelTabShorts => 'Shorts';

  @override
  String get channelTabMarkers => 'Marker';

  @override
  String get channelTabImages => 'Bilder';

  @override
  String get channelTabGalleries => 'Galerien';

  @override
  String get channelTabAbout => 'Info';

  @override
  String get channelAboutEmpty => 'Hier gibt es noch nichts';

  @override
  String get channelLinks => 'Links';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get openLink => 'Link öffnen';

  @override
  String openLinkFailed(String url) {
    return '$url konnte nicht geöffnet werden';
  }

  @override
  String get openInStash => 'In Stash öffnen';

  @override
  String get fieldAliases => 'Auch bekannt als';

  @override
  String get fieldDeathDate => 'Gestorben';

  @override
  String get fieldCountry => 'Land';

  @override
  String get fieldEthnicity => 'Ethnie';

  @override
  String get fieldHairColor => 'Haarfarbe';

  @override
  String get fieldEyeColor => 'Augenfarbe';

  @override
  String get fieldHeight => 'Größe';

  @override
  String get fieldWeight => 'Gewicht';

  @override
  String get fieldMeasurements => 'Maße';

  @override
  String get fieldCareer => 'Karriere';

  @override
  String get fieldTattoos => 'Tattoos';

  @override
  String get fieldPiercings => 'Piercings';

  @override
  String heightCm(int cm) {
    return '$cm cm';
  }

  @override
  String weightKg(int kg) {
    return '$kg kg';
  }

  @override
  String get themeWelcomeTitle => 'Wähle dein Design';

  @override
  String get themeWelcomeText =>
      'Hell oder dunkel und eine Akzentfarbe. Das kannst du jederzeit in den Einstellungen ändern.';

  @override
  String get lockScreenControls => 'Auf dem Sperrbildschirm anzeigen';

  @override
  String get lockScreenControlsSubtitle =>
      'Titel, Vorschaubild und Steuerung auf dem Sperrbildschirm und in der Benachrichtigung. Für mehr Diskretion aus lassen.';

  @override
  String get libraryMarkers => 'Marker';

  @override
  String get markersEmpty => 'Noch keine Marker';

  @override
  String get markersEmptyHint => 'Markiere eine Stelle im Player mit „Marker“.';

  @override
  String get markersPlayAsShorts => 'Als Loops abspielen';

  @override
  String get markerPlayAsShort => 'Als Loop abspielen';

  @override
  String get markerMoreOptions => 'Marker-Optionen';

  @override
  String markersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Marker',
      one: '1 Marker',
    );
    return '$_temp0';
  }

  @override
  String get hideInSwitcherLocked =>
      'Immer an, solange die App-Sperre aktiv ist.';

  @override
  String get haptics => 'Haptisches Feedback';

  @override
  String get hapticsOff => 'Aus';

  @override
  String get hapticsLight => 'Wenig';

  @override
  String get hapticsNormal => 'Normal';

  @override
  String get feedPreviews => 'Vorschauen in Listen abspielen';

  @override
  String get previewsOffSummary => 'Vorschauen aus';

  @override
  String get feedPreviewsSubtitle =>
      'Das erste vollständig sichtbare Video spielt eine kurze Vorschau.';

  @override
  String get feedPreviewDelay => 'Vorschau startet nach';

  @override
  String secondsValue(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get markerPreviews => 'Marker-Vorschauen abspielen';

  @override
  String get markerPreviewsSubtitle =>
      'Marker zeigen einen kurzen Clip in Dauerschleife statt eines Standbilds.';

  @override
  String get previewsWifiOnly => 'Nur im WLAN';

  @override
  String get previewsWifiOnlySubtitle =>
      'Über mobile Daten spielen keine Vorschauen.';

  @override
  String get previewsHint =>
      'Vorschauen brauchen Stashs animierte (WebP-)Vorschauen, die Stash standardmäßig nicht erstellt. Erzeuge sie in Stash unter Einstellungen → Aufgaben → Generieren mit „Animierte Bildvorschauen“ und „Animierte Vorschau für Markierungen“.';

  @override
  String get sectionAbout => 'Über';

  @override
  String get appVersion => 'Version';

  @override
  String appVersionValue(String version, String build) {
    return '$version (Build $build)';
  }

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get openSourceLicensesSubtitle =>
      'Lizenzen der Pakete, die StashTube verwendet';

  @override
  String get aboutLegalese =>
      'Ein Client für Stash-Server. Nicht mit dem Stash-Projekt verbunden.';

  @override
  String get feedbackTitle => 'Feedback und Fehler';

  @override
  String get feedbackSubtitle => 'Melde Fehler oder teile Ideen auf GitHub';

  @override
  String get helpGuideTitle => 'Hilfe und Anleitung';

  @override
  String get helpGuideSubtitle => 'So benutzt du StashTube, auf der Website';

  @override
  String get websiteTitle => 'Website';

  @override
  String get websiteSubtitle => 'Downloads und Dokumentation';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get privacyPolicySubtitle => 'Was die App speichert und sendet';

  @override
  String get pinTooManyAttempts => 'Zu viele falsche PINs.';

  @override
  String pinTryAgainIn(String time) {
    return 'Neuer Versuch in $time.';
  }

  @override
  String get insecureConnectionTitle => 'Unverschlüsselte Verbindung';

  @override
  String insecureConnectionBody(String host) {
    return '$host liegt außerhalb deines Heimnetzes und wird über unverschlüsseltes HTTP erreicht. Dein API-Key oder Passwort und alles, was du ansiehst, können unterwegs mitgelesen werden. Nutze https:// oder ein VPN.';
  }

  @override
  String get connectAnyway => 'Trotzdem verbinden';

  @override
  String get castApiKeyHint =>
      'Beim Streamen erhält das Cast-Gerät die Stream-Adresse samt deinem API-Key. Andere Geräte in diesem WLAN können sie unter Umständen auslesen.';

  @override
  String get serverTasks => 'Server-Aufgaben';

  @override
  String get serverTasksSubtitle => 'Scannen, Generieren, Vorschauen prüfen';

  @override
  String get sectionPreviewCheck => 'Vorschauen auf dem Server';

  @override
  String get previewCheckAnimated => 'Animierte Vorschauen (WebP)';

  @override
  String get previewCheckVideo => 'Video-Vorschauen (MP4)';

  @override
  String get previewCheckMarkers => 'Marker-Vorschauen (WebP)';

  @override
  String previewCheckFound(int found, int checked) {
    return 'Bei $found von $checked Stichproben vorhanden';
  }

  @override
  String get previewCheckNothing => 'Keine Szenen zum Prüfen';

  @override
  String get previewCheckMissingHint =>
      'Listen und Marker spielen die animierten Vorschauen, die Stash standardmäßig nicht erstellt. Erzeuge sie hier oder stelle in den Einstellungen das Vorschau-Format auf Video um.';

  @override
  String get generateAnimatedPreviews => 'Animierte Vorschauen erzeugen';

  @override
  String get checkAgain => 'Erneut prüfen';

  @override
  String get sectionTasks => 'Aufgaben';

  @override
  String get taskScan => 'Bibliothek scannen';

  @override
  String get taskScanSubtitle => 'Findet neue und geänderte Dateien';

  @override
  String get taskGenerate => 'Generieren';

  @override
  String get taskGenerateSubtitle =>
      'Vorschauen, Sprites, Cover u. a. für Dateien, denen sie fehlen';

  @override
  String get taskAutoTag => 'Automatisch taggen';

  @override
  String get taskAutoTagSubtitle =>
      'Ordnet Darsteller, Studios und Tags zu, die in Dateipfaden vorkommen';

  @override
  String get taskClean => 'Aufräumen';

  @override
  String get taskCleanSubtitle =>
      'Entfernt Einträge von Dateien, die es nicht mehr gibt';

  @override
  String get taskCleanConfirm =>
      'Einträge fehlender Dateien aus der Bibliothek entfernen? Ihre Bewertungen, Wiedergaben und Marker gehen verloren.';

  @override
  String get taskScanGenerates => 'Für neue Dateien auch erzeugen';

  @override
  String get startTask => 'Starten';

  @override
  String get taskStarted => 'Aufgabe auf dem Server gestartet';

  @override
  String taskFinishedNamed(String task) {
    return 'Fertig: $task';
  }

  @override
  String taskFailedNamed(String task) {
    return 'Fehlgeschlagen: $task';
  }

  @override
  String get sectionNotifications => 'Benachrichtigungen';

  @override
  String get systemNotifications => 'Systembenachrichtigungen';

  @override
  String get systemNotificationsSubtitle =>
      'Meldet, wenn eine von dir gestartete Server-Aufgabe endet, während StashTube im Hintergrund ist. Nur solange das System die App laufen lässt: Android beendet sie nach einer Weile, iOS pausiert sie kurz nach dem Verlassen.';

  @override
  String get discreetNotifications => 'Diskrete Benachrichtigungen';

  @override
  String get discreetNotificationsSubtitle =>
      'Nur „StashTube“ und ein neutraler Text, ohne Aufgaben- oder Servernamen. Auf dem Sperrbildschirm ausgeblendet.';

  @override
  String get notificationsDenied => 'Benachrichtigungen nicht erlaubt';

  @override
  String get notificationsDeniedBody =>
      'StashTube darf keine Benachrichtigungen zeigen. Erlaube sie in den Systemeinstellungen und schalte sie dann hier wieder ein.';

  @override
  String get notificationTaskFinished => 'Eine Aufgabe ist fertig';

  @override
  String get notificationTaskFailed => 'Eine Aufgabe ist fehlgeschlagen';

  @override
  String get sectionJobs => 'Laufende Aufgaben';

  @override
  String get noJobs => 'Keine laufenden Aufgaben';

  @override
  String get stopJob => 'Aufgabe abbrechen';

  @override
  String get jobReady => 'Wartet';

  @override
  String get jobRunning => 'Läuft';

  @override
  String get jobFinished => 'Fertig';

  @override
  String get jobStopping => 'Wird abgebrochen';

  @override
  String get jobCancelled => 'Abgebrochen';

  @override
  String get jobFailed => 'Fehlgeschlagen';

  @override
  String get optionRescan => 'Unveränderte Dateien neu scannen';

  @override
  String get optionCovers => 'Cover';

  @override
  String get optionPreviews => 'Video-Vorschauen (MP4)';

  @override
  String get optionImagePreviews => 'Animierte Vorschauen (WebP)';

  @override
  String get optionSprites => 'Vorschaubilder der Zeitleiste (Sprites)';

  @override
  String get optionMarkers => 'Marker-Vorschauen (MP4)';

  @override
  String get optionMarkerImagePreviews => 'Animierte Marker-Vorschauen (WebP)';

  @override
  String get optionMarkerScreenshots => 'Marker-Standbilder';

  @override
  String get optionPhashes => 'Wahrnehmungs-Hashes (Duplikate)';

  @override
  String get previewSource => 'Vorschau-Format';

  @override
  String get previewSourceAnimated => 'Animiertes Bild (WebP)';

  @override
  String get previewSourceVideo => 'Video (MP4)';

  @override
  String get previewSourceVideoHint =>
      'Video-Vorschauen nutzen den Video-Decoder des Telefons und laufen flüssig; jede öffnet kurz einen eigenen Videoplayer. Animierte Bilder werden Bild für Bild dekodiert und können bei großen Vorschauen ruckeln. Marker spielen weiter die WebP-Vorschauen.';

  @override
  String get previewsOnServer => 'Vorschauen auf dem Server prüfen';

  @override
  String get previewsOnServerSubtitle =>
      'Ob Stash sie erstellt hat, und fehlende erzeugen';

  @override
  String get introSkip => 'Überspringen';

  @override
  String get introNext => 'Weiter';

  @override
  String get introDone => 'Los geht\'s';

  @override
  String introProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get introTour => 'Einführung';

  @override
  String get introTourSubtitle =>
      'So funktioniert StashTube: Player, Shorts und Loops, Bibliothek';

  @override
  String get introWelcomeTitle => 'Willkommen bei StashTube';

  @override
  String get introWelcomeText =>
      'Deine Stash-Bibliothek, durchstöbert wie YouTube. Die Startseite zeigt neue und zufällige Szenen mit Filtern und Sortier-Chips; die Suche findet Szenen, Bilder, Galerien, Darsteller und Studios an einem Ort.';

  @override
  String get introPlayerTitle => 'Der Player';

  @override
  String get introPlayerText =>
      'Tippe auf ein Video, um es abzuspielen; wische den Player nach unten, damit es in der Mini-Leiste weiterläuft. Doppeltippen links oder rechts spult, Gedrückthalten spielt mit 2×, zwei Finger zoomen. Öffnest du ein weiteres Video aus „Up next“, springen die Pfeile neben Play zwischen ihnen hin und her.';

  @override
  String get introShortsTitle => 'Shorts und Loops';

  @override
  String get introShortsText =>
      'Der Shorts-Tab hat oben zwei Feeds: Shorts sind kurze (Hochkant-)Videos zum Durchwischen. Loops sind Szenenmarker, die sich wie ein GIF einzeln wiederholen. Über den Regler wählst du Lieblings-Tags, Länge und „Nur Hochkant“.';

  @override
  String get introLibraryTitle => 'Bibliothek und Du';

  @override
  String get introLibraryText =>
      'Die Bibliothek enthält alle Szenen, Bilder und Galerien. „Du“ sammelt Verlauf, Später ansehen, Gruppen, Marker, Darsteller, Studios, Tags und Statistik. Welche Tabs unten stehen, bestimmst du in den Einstellungen.';

  @override
  String get introFavoritesTitle => 'Favoriten und Bewertungen';

  @override
  String get introFavoritesText =>
      'Markiere Darsteller und Studios als Favoriten und bewerte sie und deine Szenen mit Sternen. Favoriten bekommen einen eigenen Feed; langes Drücken auf eine Kachel oder ihr ⋮ zeigt weitere Aktionen. Du kannst auch Metadaten bearbeiten und Darsteller, Studios, Tags und Gruppen anlegen.';

  @override
  String get introSettingsTitle => 'Mach sie dir zu eigen';

  @override
  String get introSettingsText =>
      'Dein Avatar oben rechts wechselt den Server und öffnet die Einstellungen: App-Sperre, Vorschauen, wie Vorschaubilder passen, Haptik, Wiedergabe und mehr. Dort findest du unter „Über“ auch diese Einführung wieder.';

  @override
  String get whatsNewTitle => 'Neu in StashTube';

  @override
  String get whatsNewDone => 'Verstanden';

  @override
  String get whatsNewSubtitle => 'Was die letzten Updates gebracht haben';

  @override
  String get whatsNew4Title =>
      'Videos in Galerien, feste Filterleisten und schnellere Gesten';

  @override
  String get whatsNew4 =>
      'Videodateien in Galerien laufen im Bildbetrachter, mit Zoom, Doppeltipp zum Spulen und Halten für 2×; breite Clips drehen sich mit dem Handy.\nDie Clips einer Galerie als Shorts abspielen, aus dem Raster oder dem Bildbetrachter.\nFilter- und Sortierleisten bleiben in jeder Liste oben, und ein „Nach oben“-Button springt in langen Listen zurück.\nDoppeltipp auf „Du“ in der Tab-Leiste wechselt den Server; ein Bild nach oben wischen zeigt seine Infos.\nFavoriten: Doppeltipp auf „Alle“ zeigt alle Lieblingsdarsteller, auf einen Darsteller seinen Kanal.\nTag-Seiten haben Filter.';

  @override
  String get whatsNew4More =>
      'Doppeltipp zum Spulen: Beim Seitenwechsel braucht es einen neuen Doppeltipp.\nDer „Nach oben“-Button lässt sich unter Einstellungen → Darstellung ausschalten.';

  @override
  String get whatsNew3Title =>
      'Zurück an derselben Stelle, Favoriten und eine sicherere App-Sperre';

  @override
  String get whatsNew3 =>
      'Listen behalten ihre Position, wenn du das Handy für den Vollbildmodus drehst und zurückkommst.\nFavoriten: Oben „Alle“ oder einen Darsteller wählen; langes Drücken öffnet seinen Kanal.\nBeim Zoomen erscheinen „Original“ und „Füllen“, wenn es einrastet, und Hilfslinien, wo das Bild einrastet.\nPIN ändern oder die App-Sperre ausschalten geht mit Face ID oder Fingerabdruck, auch wenn du die PIN vergessen hast.\nDein API-Key und Login gehen nur an deinen Server, und eine Warnung erscheint, wenn ein Proxy falsche Medienadressen herausgibt.';

  @override
  String get whatsNew3More =>
      'Die PIN wird mit einem viel langsameren Hash gespeichert; deine PIN bleibt dieselbe.\nLässt sich die PIN nach einer Wiederherstellung nicht lesen, bleibt die App gesperrt und bietet per Biometrie eine neue PIN oder das Zurücksetzen an.\nEin Passwort in einer Server-Adresse liegt im sicheren Speicher des Geräts.\nWeniger Anfragen: Listen sammeln sich nicht mehr in einem Cache, und die Vorschauprüfung lädt keine ganzen Dateien mehr.';

  @override
  String get whatsNew2Title => 'Untertitel, Zoom ohne schwarze Balken und mehr';

  @override
  String get whatsNew2 =>
      'Untertitel: Wähle die Untertitel, die dein Stash zu einem Video hat; die Sprache gilt auch für die nächsten.\nMit zwei Fingern auf den ganzen Bildschirm ziehen, ohne schwarze Balken; es rastet bei voller Breite und in der Mitte ein, mit leichtem Tick.\nDoppeltippen zum Spulen zeigt eine Halbscheibe über der angetippten Seite, die ein- und ausblendet.\nVideos können vor dem Abspielen ganz puffern und behalten Position und Bild, wenn du in die App zurückkommst.\nEin Countdown, bevor das nächste Video der Warteschlange startet.\nDas aktuelle Bild als Foto speichern.';

  @override
  String get whatsNew1Title => 'Loops, eine neue Player-Seite und mehr';

  @override
  String get whatsNew1 =>
      'Neue Navigation: Start · Shorts · Suche · Bibliothek · Du.\nLoops: Szenenmarker, die sich von selbst wiederholen. Umschalten oben im Shorts-Tab.\nNeue Player-Seite: Bewertung, O-Zähler, Später ansehen, Marker und Mehr in einer Leiste.\nSuchvorschläge schon beim Tippen.\nDoppeltippen zum Spulen summiert sich wie bei YouTube: 5, 10, 20, 30 Sekunden …\nZurück und vor zwischen geöffneten Videos, mit Pfeilen neben Play.\nDarsteller- und Studioseiten mit Tabs: Videos, Shorts, Marker, Bilder, Galerien, Info.\nFavoriten: die neuesten Videos deiner Lieblingsdarsteller.';

  @override
  String get whatsNew1More =>
      'Der Du-Tab bündelt Verlauf, Später ansehen, Gruppen und Marker.\nSchrittweite und Zählung beim Spulen unter Einstellungen → Wiedergabe.\nSterne und Favoriten für Darsteller und Studios.\nDarsteller, Studios und Gruppen anlegen.\n„Ganzes Video“ aus einem Short spielt dort weiter, wo das Short war.\nAuf dem Tablet steht das Video neben „Als Nächstes“.\nBild-im-Bild öffnet im Format des Videos.\nServer-Aufgaben: Scannen, Generieren, Auto-Tag und Aufräumen.\nEine Prüfung fehlender Vorschauen.\nEine Benachrichtigung, wenn eine Server-Aufgabe fertig ist (optional).\nMarker mit Start und Ende bei neueren Stash-Versionen.\n„Neu seit deinem letzten Besuch“ auf der Startseite.\nVerständliche Wiedergabefehler mit „Erneut versuchen“ und „Qualität wechseln“.\nEin Hinweis, wenn der Server nicht erreichbar ist; geladene Listen bleiben.\nEinfacherer Login: Zugangsdaten erst, wenn der Server sie verlangt.\nBilddetails hinter dem (i)-Knopf; nach unten wischen schließt ein Bild.\nDer Würfel auf der Startseite spielt eine zufällige Szene.\nDie Sehzeit als Diagramm in der Statistik.\nEine Touch-Sperre im Vollbild.\nAuf dem Handy bleibt die App hochkant; Kippen mit einem breiten Video dreht es ins Vollbild.\nWährend ein Short läuft, zeigt er nur die wichtigsten Knöpfe und blendet seinen Text aus; Pausieren zeigt den Rest.\nMarker per langem Drücken bearbeiten oder löschen.\nHochkant-Szenen erscheinen ganz in den Vorschaubildern, oder gefüllt (Einstellungen).\nEine Einführung in die App (Einstellungen → Über).\nEinstellungen nach Kategorien geordnet.\nFeedback und Fehler direkt aus Einstellungen → Über.';

  @override
  String whatsNewShowMore(int count) {
    return '$count weitere anzeigen';
  }

  @override
  String get whatsNewShowLess => 'Weniger anzeigen';

  @override
  String get markerEdit => 'Marker bearbeiten';

  @override
  String markerEditAt(String time) {
    return 'Marker bei $time bearbeiten';
  }

  @override
  String get markerDelete => 'Marker löschen';

  @override
  String get markerDeleteTitle => 'Marker löschen?';

  @override
  String markerDeleteConfirm(String title, String time) {
    return '„$title“ bei $time wird aus der Szene entfernt.';
  }

  @override
  String get markerDeleteAction => 'Löschen';

  @override
  String get markerDeleted => 'Marker gelöscht';

  @override
  String get markerSaved => 'Marker gespeichert';

  @override
  String get pinLostTitle => 'Die PIN ist nicht mehr auf diesem Gerät';

  @override
  String get pinLostBody =>
      'Die App-Sperre ist an, aber ihre PIN ließ sich nicht aus dem sicheren Speicher des Geräts lesen, zum Beispiel nach dem Wiederherstellen eines Backups.';

  @override
  String get pinLostBiometricHint =>
      'Entsperre mit Face ID oder Fingerabdruck, um eine neue PIN festzulegen.';

  @override
  String get pinLostResetHint =>
      'Oder setze die App zurück: Alles, was StashTube auf diesem Gerät gespeichert hat, wird entfernt.';

  @override
  String get resetApp => 'App zurücksetzen';

  @override
  String get resetAppTitle => 'StashTube zurücksetzen?';

  @override
  String get resetAppBody =>
      'Alle Server, Einstellungen, Listen und zwischengespeicherten Bilder werden von diesem Gerät entfernt und die App-Sperre wird ausgeschaltet. Auf deinen Stash-Servern ändert sich nichts.';

  @override
  String get chooseNewPin => 'Neue PIN festlegen';

  @override
  String get mediaOriginTitle => 'Bilder und Videos laden eventuell nicht';

  @override
  String mediaOriginBody(String media, String server) {
    return 'Stash gibt Medienadressen auf $media heraus, StashTube verbindet sich aber mit $server. Dein API-Key oder Login geht nur an $server, diese Anfragen gehen deshalb ohne ihn raus. Hinter einem Reverse-Proxy: den Host-Header weitergeben und X-Forwarded-Proto setzen.';
  }

  @override
  String get mediaOriginHide => 'Ausblenden';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteFilesWarning =>
      'Die Dateien sind dann endgültig weg, nicht nur aus Stash.';

  @override
  String get deleteSceneTitle => 'Szene löschen?';

  @override
  String deleteScenesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen löschen?',
      one: '1 Szene löschen?',
    );
    return '$_temp0';
  }

  @override
  String deleteSceneMessage(String title) {
    return '„$title“ wird aus Stash entfernt, mit seinen Markern und erzeugten Vorschauen.';
  }

  @override
  String deleteScenesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die $count Szenen werden aus Stash entfernt, mit ihren Markern und erzeugten Vorschauen.',
      one:
          'Die Szene wird aus Stash entfernt, mit ihren Markern und erzeugten Vorschauen.',
    );
    return '$_temp0';
  }

  @override
  String deleteSceneFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auch die Videodateien von der Festplatte löschen',
      one: 'Auch die Videodatei von der Festplatte löschen',
    );
    return '$_temp0';
  }

  @override
  String deleteFailed(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String scenesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen gelöscht',
      one: 'Szene gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get deletePerformerTitle => 'Performer löschen?';

  @override
  String get deleteStudioTitle => 'Studio löschen?';

  @override
  String get deleteTagTitle => 'Tag löschen?';

  @override
  String get deleteGroupTitle => 'Gruppe löschen?';

  @override
  String get deleteGalleryTitle => 'Galerie löschen?';

  @override
  String deleteItemMessage(String name) {
    return '„$name“ wird aus Stash entfernt. Die Szenen bleiben, nur ohne diese Zuordnung.';
  }

  @override
  String deleteGalleryMessage(String name) {
    return '„$name“ wird aus Stash entfernt. Die Bilder bleiben, außer du löschst auch die Dateien.';
  }

  @override
  String get deleteGalleryFiles =>
      'Auch das ZIP bzw. die Bilder des Ordners von der Festplatte löschen';

  @override
  String deleted(String name) {
    return '„$name“ gelöscht';
  }

  @override
  String get mergeTitle => 'Zusammenführen?';

  @override
  String mergeMessage(String names, String into) {
    return '$names werden in $into zusammengeführt: alles, wo sie zugeordnet sind, geht an $into, und sie werden gelöscht.';
  }

  @override
  String get mergeAction => 'Zusammenführen';

  @override
  String mergeFailed(String error) {
    return 'Zusammenführen fehlgeschlagen: $error';
  }

  @override
  String merged(int count, String into) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in $into zusammengeführt',
      one: '1 in $into zusammengeführt',
    );
    return '$_temp0';
  }

  @override
  String get mergePerformersInto => 'Andere Performer hier zusammenführen';

  @override
  String get mergeTagsInto => 'Andere Tags hier zusammenführen';

  @override
  String get deletePerformer => 'Performer löschen';

  @override
  String get deleteStudio => 'Studio löschen';

  @override
  String get deleteTag => 'Tag löschen';

  @override
  String get deleteGroup => 'Gruppe löschen';

  @override
  String get deleteGallery => 'Galerie löschen';

  @override
  String get deleteScene => 'Szene löschen';

  @override
  String get deleteImage => 'Bild löschen';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get setCoverFromFrame => 'Dieses Bild als Cover verwenden';

  @override
  String get setCoverJob => 'Neues Cover';

  @override
  String get coverGenerating => 'Stash erstellt das neue Cover';

  @override
  String get selected => 'Ausgewählt';

  @override
  String get notSelected => 'Nicht ausgewählt';

  @override
  String get selectScenes => 'Auswählen';

  @override
  String get selectScenesHint =>
      'Um mehrere Szenen auf einmal zu ändern. Tipp: Szene gedrückt halten.';

  @override
  String get selectionClear => 'Auswahl aufheben';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get selectAllLoaded => 'Alle geladenen auswählen';

  @override
  String get bulkMoreActions => 'Weitere Aktionen';

  @override
  String get bulkRemoveTags => 'Tags entfernen';

  @override
  String bulkRemoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entfernen',
      zero: 'Entfernen',
    );
    return '$_temp0';
  }

  @override
  String get bulkNothingToRemove => 'Die ausgewählten Szenen haben keine.';

  @override
  String get bulkAddPerformers => 'Performer hinzufügen';

  @override
  String get bulkRemovePerformers => 'Performer entfernen';

  @override
  String get bulkSetStudio => 'Studio festlegen';

  @override
  String get bulkRate => 'Bewerten';

  @override
  String bulkRateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen bewerten',
      one: '1 Szene bewerten',
    );
    return '$_temp0';
  }

  @override
  String get bulkMarkOrganized => 'Als organisiert markieren';

  @override
  String get bulkMarkUnorganized => 'Als nicht organisiert markieren';

  @override
  String bulkSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen geändert',
      one: '1 Szene geändert',
    );
    return '$_temp0';
  }

  @override
  String get mergeScenes => 'Zu einer Szene zusammenführen';

  @override
  String get mergeScenesHint =>
      'Für Kopien desselben Videos: eine Szene mit allen Dateien';

  @override
  String get mergeScenesTitle => 'Szenen zusammenführen';

  @override
  String get mergeScenesKeep =>
      'Welche soll bleiben? Dateien, Wiedergaben und O\'s der anderen gehen an sie, die anderen werden gelöscht.';

  @override
  String deleteScenesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen löschen',
      one: 'Szene löschen',
    );
    return '$_temp0';
  }

  @override
  String get editImage => 'Bild bearbeiten';

  @override
  String get rateThisImage => 'Dieses Bild bewerten';

  @override
  String get setGalleryCover => 'Als Galerie-Cover verwenden';

  @override
  String get galleryCoverSet => 'Galerie-Cover geändert';

  @override
  String get galleryCoverReset => 'Cover zurücksetzen';

  @override
  String get galleryChapterAddHere => 'Hier ein Kapitel beginnen';

  @override
  String galleryChapterNew(int index) {
    return 'Neues Kapitel ab Bild $index';
  }

  @override
  String get galleryChapterRename => 'Kapitel umbenennen';

  @override
  String get galleryChapters => 'Kapitel';

  @override
  String get galleryChapterDelete => 'Kapitel löschen';

  @override
  String get galleryChapterDeleted => 'Kapitel gelöscht';

  @override
  String galleryChapterAt(String title, int index) {
    return '$title, Bild $index';
  }

  @override
  String get galleryChaptersHint =>
      'Öffne ein Bild und wähle in seinem Menü „Hier ein Kapitel beginnen“.';

  @override
  String get deleteImageTitle => 'Bild löschen?';

  @override
  String deleteImageMessage(String title) {
    return '„$title“ wird aus Stash entfernt.';
  }

  @override
  String get deleteImageFile => 'Auch die Datei von der Festplatte löschen';

  @override
  String get imageDeleted => 'Bild gelöscht';

  @override
  String get imageMenu => 'Bildoptionen';

  @override
  String get saveFilter => 'Filter speichern';

  @override
  String get saveAsNew => 'Als neuen speichern';

  @override
  String replaceFilter(String name) {
    return '„$name“ ersetzen';
  }

  @override
  String filterSaved(String name) {
    return 'Filter „$name“ gespeichert';
  }

  @override
  String get renameFilter => 'Filter umbenennen';

  @override
  String get deleteFilter => 'Filter löschen';

  @override
  String get deleteFilterTitle => 'Filter löschen?';

  @override
  String deleteFilterMessage(String name) {
    return '„$name“ wird entfernt, auch in der Web-Oberfläche. Die Szenen bleiben.';
  }

  @override
  String get savedFilterOptions => 'Umbenennen oder löschen';

  @override
  String get duplicatesTitle => 'Doppelte Szenen';

  @override
  String get duplicatesSubtitle =>
      'Kopien desselben Videos zum Zusammenführen oder Löschen';

  @override
  String get duplicatesExact => 'Exakt';

  @override
  String get duplicatesHigh => 'Hoch';

  @override
  String get duplicatesMedium => 'Mittel';

  @override
  String get duplicatesLow => 'Niedrig';

  @override
  String get duplicatesSameLength => 'Gleiche Länge';

  @override
  String get duplicatesNone => 'Keine Duplikate gefunden';

  @override
  String get duplicatesNoneHint =>
      'Stash vergleicht die Wahrnehmungs-Hashes (phashes) der Videos. Erzeuge sie in den Server-Aufgaben, falls sie fehlen, oder senke die Genauigkeit.';

  @override
  String duplicateGroupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gruppen ähnlicher Szenen',
      one: '1 Gruppe ähnlicher Szenen',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesBest => 'Beste Qualität';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String serverVersionLabel(String version) {
    return 'Stash $version';
  }

  @override
  String get serverVersionUnknown => 'Stash';

  @override
  String updateAvailable(String version) {
    return 'Update verfügbar: $version';
  }

  @override
  String get updateNone => 'Aktuell';

  @override
  String get updateUnknown => 'Updates konnten nicht geprüft werden';

  @override
  String get databaseLabel => 'Datenbank';

  @override
  String databaseSchema(int version) {
    return 'Schema-Version $version';
  }

  @override
  String get migrateTitle => 'Datenbank migrieren?';

  @override
  String get migrateMessage =>
      'Stash wurde aktualisiert, und die Datenbank muss auf die neue Version migriert werden. Stash sichert die Datenbank vorher. Das kann eine Weile dauern; lass Stash währenddessen laufen.';

  @override
  String migrateMessageSchemas(int from, int to) {
    return 'Stash wurde aktualisiert, und die Datenbank muss von Schema $from auf $to migriert werden. Stash sichert die Datenbank vorher. Das kann eine Weile dauern; lass Stash währenddessen laufen.';
  }

  @override
  String get migrateAction => 'Migrieren';

  @override
  String get migrateRunning => 'Datenbank wird migriert …';

  @override
  String get migrateRunningHint =>
      'Lass Stash laufen. Die App macht weiter, sobald der Server bereit ist.';

  @override
  String get migrateLeaveHint =>
      'Das dauert gerade etwas. Du kannst das Fenster schließen; die Migration läuft auf dem Server weiter.';

  @override
  String get migrateLeft =>
      'Die Migration läuft auf dem Server eventuell noch.';

  @override
  String get migrateDone => 'Datenbank migriert';

  @override
  String migrateFailed(String error) {
    return 'Die Migration ist fehlgeschlagen: $error';
  }

  @override
  String get migrateBannerTitle => 'Die Datenbank muss migriert werden';

  @override
  String get migrateBannerBody =>
      'Stash wurde aktualisiert. Bis die Datenbank migriert ist, zeigt der Server nichts an.';

  @override
  String get backupDatabase => 'Datenbank sichern';

  @override
  String get backupDatabaseSubtitle => 'Eine Kopie im Backup-Ordner von Stash';

  @override
  String get backupDatabaseConfirm =>
      'Stash speichert eine Kopie der Datenbank in seinem Backup-Ordner (standardmäßig neben der Datenbank).';

  @override
  String get backupAction => 'Sichern';

  @override
  String get backupDone => 'Datenbank gesichert';

  @override
  String get optimiseDatabase => 'Datenbank optimieren';

  @override
  String get optimiseDatabaseSubtitle =>
      'Verdichtet sie und aktualisiert ihre Statistiken';

  @override
  String get optimiseDatabaseConfirm =>
      'Stash verdichtet die Datenbank und aktualisiert ihre Statistiken. Bei einer großen Bibliothek dauert das einige Minuten, in denen Stash langsam sein kann.';

  @override
  String get serverLog => 'Server-Log';

  @override
  String get serverLogSubtitle => 'Die letzten Meldungen von Stash';

  @override
  String get serverLogEmpty => 'Keine Meldungen auf dieser Stufe';

  @override
  String get logDebug => 'Debug';

  @override
  String get logInfo => 'Info';

  @override
  String get logWarning => 'Warnung';

  @override
  String get logError => 'Fehler';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get stopAllJobs => 'Alle stoppen';

  @override
  String get whatsNew5Title => 'Die Bibliothek verwalten';

  @override
  String get whatsNew5 =>
      'Halte eine Szene gedrückt, um mehrere auszuwählen, und tagge, bewerte, setze das Studio oder lösche sie auf einmal.\nSzenen, Bilder, Galerien, Performer, Studios, Tags und Gruppen löschen, auf Wunsch mit den Dateien.\nBilder bewerten, O\'s zählen und ihre Angaben bearbeiten, über das ⋮ im Bildbetrachter.\nDen aktuellen Filter als Chip speichern (auch für die Web-Oberfläche); einen Chip halten zum Umbenennen oder Löschen.\nDoppelte Szenen: Kopien desselben Videos finden, die beste behalten oder sie zusammenführen.\nNach einem Stash-Update die Datenbank direkt in der App migrieren.';

  @override
  String get whatsNew5More =>
      'Das Bild auf dem Schirm als Cover der Szene verwenden (Mehr im Player).\nKapitel in Galerien, und jedes Bild als Galerie-Cover.\nPerformer oder Tags zu einem zusammenführen (Bearbeiten → Zusammenführen).\nServer-Aufgaben: Stash-Version und Updates, das Server-Log, Datenbank sichern und optimieren, alle Jobs stoppen.';

  @override
  String get filterPerformersAllOf => 'Performer (alle)';

  @override
  String get filterChoosePerformers => 'Performer wählen';

  @override
  String get filterStudiosAnyOf => 'Studios (eines davon, mit Unterstudios)';

  @override
  String get filterAddStudio => 'Studio hinzufügen';

  @override
  String get filterWatched => 'Gesehen';

  @override
  String get filterUnwatched => 'Ungesehen';

  @override
  String get cleanupTitle => 'Aufräum-Stapel';

  @override
  String get cleanupSubtitle => 'Noch nicht organisierte Szenen durchgehen';

  @override
  String get cleanupSkip => 'Überspringen';

  @override
  String get cleanupOpenInPlayer => 'Im Player öffnen';

  @override
  String get cleanupKeep => 'Behalten';

  @override
  String get cleanupRating => 'Bewertung';

  @override
  String get cleanupMarked => 'Zum Löschen vorgemerkt';

  @override
  String cleanupPosition(int position, int total) {
    return '$position von $total';
  }

  @override
  String get cleanupEmpty => 'Nichts aufzuräumen';

  @override
  String get cleanupEmptyHint => 'Alle Szenen sind als organisiert markiert.';

  @override
  String get cleanupDone => 'Das war der ganze Stapel';

  @override
  String get cleanupDoneHint =>
      'Übersprungene Szenen sind beim nächsten Öffnen wieder da.';

  @override
  String cleanupReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vorgemerkte Szenen prüfen',
      one: '1 vorgemerkte Szene prüfen',
    );
    return '$_temp0';
  }

  @override
  String get cleanupReviewTitle => 'Zum Löschen vorgemerkt';

  @override
  String get cleanupNothingMarked => 'Nichts zum Löschen vorgemerkt';

  @override
  String get markerReel => 'Marker-Reel';

  @override
  String get playMarkerReel => 'Marker-Reel abspielen';

  @override
  String reelPart(int index, int total) {
    return 'Reel $index/$total';
  }

  @override
  String get previousPart => 'Vorheriger Abschnitt';

  @override
  String get nextPart => 'Nächster Abschnitt';

  @override
  String get leaveReel => 'Ganzes Video';

  @override
  String get skipMarked => 'Überspringen';

  @override
  String get skipSettingsTitle => 'Markierte Stellen überspringen';

  @override
  String get skipNoTags => 'Keine Tags gewählt';

  @override
  String get skipTagsHint =>
      'Solange das Video in einem Marker mit einem dieser Tags läuft, zeigt der Player „Überspringen“.';

  @override
  String get skipChooseTags => 'Tags wählen';

  @override
  String get skipAutomatically => 'Automatisch überspringen';

  @override
  String get skipAutomaticallySubtitle =>
      'Springt ohne Nachfrage darüber. Zum Ansehen zurück in die Stelle spulen.';

  @override
  String get sectionBackup => 'Sicherung';

  @override
  String get backupSummary => 'Einstellungen exportieren und importieren';

  @override
  String get backupExport => 'Einstellungen exportieren';

  @override
  String get backupExportSubtitle =>
      'Mit den Listen „Später ansehen“ in einer Datei speichern';

  @override
  String get backupImport => 'Einstellungen importieren';

  @override
  String get backupImportSubtitle => 'Aus einer zuvor exportierten Datei';

  @override
  String get backupContents =>
      'Die Datei enthält deine App-Einstellungen, die Listen „Später ansehen“ und die Shorts-Einstellungen samt Namen und Adressen ihrer Server.\nSie enthält nie API-Schlüssel, Passwörter, Anmeldungen oder deine PIN. App-Sperre, App-Symbol und Suchverlauf bleiben auf diesem Gerät.';

  @override
  String get backupImportTitle => 'Einstellungen importieren?';

  @override
  String get backupApply => 'Importieren';

  @override
  String get backupImported => 'Einstellungen importiert';

  @override
  String get backupNothingToChange =>
      'Nichts zu ändern: Auf diesem Gerät ist schon alles so.';

  @override
  String get backupInvalid =>
      'Diese Datei ist keine StashTube-Sicherung oder sie ist beschädigt.';

  @override
  String get backupNewer =>
      'Diese Sicherung stammt aus einer neueren Version von StashTube. Aktualisiere zuerst die App.';

  @override
  String backupFailed(String error) {
    return 'Das hat nicht geklappt: $error';
  }

  @override
  String backupSettingsChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einstellungen ändern sich',
      one: '1 Einstellung ändert sich',
    );
    return '$_temp0';
  }

  @override
  String backupWatchLaterAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos kommen zu „Später ansehen“ dazu',
      one: '1 Video kommt zu „Später ansehen“ dazu',
    );
    return '$_temp0';
  }

  @override
  String get backupShortsSettings => 'Shorts-Einstellungen werden ersetzt';

  @override
  String get backupSkipped => 'Übersprungen';

  @override
  String backupUnknownServers(String servers) {
    return 'Auf diesem Gerät nicht gespeichert: $servers. Füge sie mit derselben Adresse hinzu und importiere dann erneut.';
  }

  @override
  String get backupDefault => 'Standard';

  @override
  String get backupOn => 'an';

  @override
  String get backupOff => 'aus';

  @override
  String get backupTheme => 'Design';

  @override
  String get backupLibraryView => 'Ansicht der Mediathek';

  @override
  String get backupSubtitleLanguage => 'Untertitelsprache';

  @override
  String get backupShortsMode => 'Shorts oder Loops';

  @override
  String get qrShowTitle => 'QR-Code anzeigen';

  @override
  String get qrShowSubtitle =>
      'Diesen Server auf einem anderen Gerät hinzufügen';

  @override
  String get qrScan => 'QR-Code scannen';

  @override
  String get qrScannerHint => 'Richte die Kamera auf den QR-Code eines Servers';

  @override
  String get qrScanHint =>
      'Öffne auf dem anderen Gerät StashTube und tippe auf „QR-Code scannen“.';

  @override
  String qrCodeFor(String name) {
    return 'QR-Code von $name';
  }

  @override
  String get qrKeyInclude => 'API-Schlüssel mitgeben';

  @override
  String get qrKeyTitle => 'API-Schlüssel mitgeben?';

  @override
  String get qrKeyWarning =>
      'Wer diesen Code scannt oder fotografiert, hat vollen Zugriff auf deinen Server. Zeige ihn nur Geräten, denen du vertraust.';

  @override
  String get qrKeyShown => 'Dieser Code enthält deinen API-Schlüssel.';

  @override
  String get qrNoPassword =>
      'Benutzername und Passwort sind nie Teil des Codes. Melde dich auf dem anderen Gerät an.';

  @override
  String get qrFilled =>
      'Aus dem QR-Code übernommen. Prüfe die Adresse und verbinde dann.';

  @override
  String get qrFilledWithKey =>
      'Adresse und API-Schlüssel aus dem QR-Code übernommen. Prüfe die Adresse und verbinde dann.';

  @override
  String get qrUnknown => 'Dieser QR-Code beschreibt keinen Stash-Server.';

  @override
  String get qrCameraDenied =>
      'StashTube darf die Kamera nicht verwenden. Erlaube es in den Systemeinstellungen.';

  @override
  String get qrCameraUnavailable => 'Die Kamera lässt sich nicht öffnen.';

  @override
  String get whatsNew10Title => 'Aufräumen, überspringen, mitnehmen';

  @override
  String get whatsNew10 =>
      'Szenen nach ungesehen, Performern und Studios filtern\nAufräum-Stapel auf „Du“: Szenen einzeln bewerten, taggen und organisieren, mit einer Vorschau, die durch die Szene springt\nNur die markierten Stellen eines Videos nacheinander ansehen: Marker-Reel über den Markern.\nIntros und mehr überspringen: Tags in Einstellungen → Wiedergabe wählen.\nTippe auf den Titel der Bibliothek, um zwischen Szenen, Bildern, Performern, Tags, deinem Verlauf und mehr zu wechseln.\nSichere deine Einstellungen und „Später ansehen“ in eine Datei und importiere sie auf einem anderen Gerät (Einstellungen → Sicherung).';

  @override
  String get whatsNew10More =>
      'Füge einen Server hinzu, indem du seinen QR-Code scannst (Einstellungen → Server → QR-Code anzeigen).\nHalte das App-Symbol gedrückt für ein zufälliges Video, Shorts, Später ansehen oder die Suche.\nWähle in der Leiste über den Videos „Längste“ oder „Kürzeste“.\nDie Bibliothek öffnet sich mit der zuletzt gewählten Ansicht.\nSpeichere die Reihenfolge mit einem Filter, um sie in StashTube oder Stash wiederzuverwenden.\nUnter Einstellungen → Über die App steht jetzt ein Link zur Datenschutzerklärung.';

  @override
  String get whatsNew11Title => 'Zuverlässiger, auch beim Streamen';

  @override
  String get whatsNew11 =>
      'Zuverlässiger: Deine Stelle im Video, gespeicherte Filter und Gruppen gehen nicht mehr verloren, und langsame Server haben mehr Zeit zu antworten.\nStreamen: Schließt du den Player, endet das Video auch auf dem Fernseher, und eine Liste läuft dort mit dem nächsten Video weiter.';

  @override
  String get whatsNew11More =>
      'Tags oder Performer von mehreren Szenen entfernen: Anfangs ist nichts angehakt, du wählst, was weg soll.\nViele Korrekturen: Untertitel bleiben beim Wechsel der Qualität an, Zurück beendet eine Auswahl statt die App, lange Listen überspringen keine Einträge mehr, und mehr lässt sich mit dem Screenreader bedienen.\nSchont langsame Server: Die App fragt seltener an, und Vorschauen stoppen, wenn sie niemand sieht.';
}
