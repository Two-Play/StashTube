// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
      other: '$countString scenes',
      one: '1 scene',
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
      other: '$countString images',
      one: '1 image',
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
      other: '$countString plays',
      one: '1 play',
      zero: 'No plays',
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
      other: '$countString saved servers',
      one: '1 saved server',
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
      other: '$countString sub-studios',
      one: '1 sub-studio',
    );
    return '$_temp0';
  }

  @override
  String get timeUpcoming => 'upcoming';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get libraryTitle => 'Library';

  @override
  String get librarySectionMenu => 'Choose what the library shows';

  @override
  String get libraryMenuTipTitle => 'More in your library';

  @override
  String get libraryMenuTipBody =>
      'Tap the title to switch between scenes, images, galleries, markers, performers, studios, tags, groups and your own lists.';

  @override
  String get libraryScenes => 'Scenes';

  @override
  String get libraryHistory => 'History';

  @override
  String get libraryWatchLater => 'Watch later';

  @override
  String get libraryGroups => 'Groups';

  @override
  String get libraryImages => 'Images';

  @override
  String get libraryGalleries => 'Galleries';

  @override
  String get libraryStats => 'Stats';

  @override
  String get historyEmpty => 'Nothing watched yet';

  @override
  String get historyEmptyHint => 'Scenes you play show up here.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPerformers => 'Performers';

  @override
  String get tabStudios => 'Studios';

  @override
  String get tabSubscriptions => 'Favorites';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabWatchLater => 'Later';

  @override
  String get tabTags => 'Tags';

  @override
  String get tabSearch => 'Search';

  @override
  String get emptyDefault => 'Nothing here yet';

  @override
  String get loading => 'Loading';

  @override
  String get loadMoreFailed => 'Couldn\'t load more – tap to retry';

  @override
  String pageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get pageLoadFailed => 'Couldn\'t load the page – try again';

  @override
  String get firstPage => 'First page';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get lastPage => 'Last page';

  @override
  String get goToPage => 'Go to page';

  @override
  String pageRange(int count) {
    return '1–$count';
  }

  @override
  String get go => 'Go';

  @override
  String get listPaging => 'Long lists';

  @override
  String get pagingInfinite => 'Infinite scrolling';

  @override
  String get pagingPages => 'Pages';

  @override
  String get channelUnknown => 'Unknown';

  @override
  String get sceneMenuPlay => 'Play';

  @override
  String get sceneMoreOptions => 'More options';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String starsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String watchedPercent(int percent) {
    return '$percent% watched';
  }

  @override
  String markerAt(String time) {
    return 'Marker at $time';
  }

  @override
  String markerFromTo(String start, String end) {
    return 'Marker from $start to $end';
  }

  @override
  String get watchLaterRemove => 'Remove from Watch later';

  @override
  String get watchLaterSave => 'Save to Watch later';

  @override
  String get editDetails => 'Edit details';

  @override
  String goTo(String name) {
    return 'Go to $name';
  }

  @override
  String get scenesEmpty => 'No scenes found';

  @override
  String get homeEmptyTitle => 'Your library is still empty';

  @override
  String get homeEmptyHint =>
      'Stash has to scan your media folders before scenes show up here. Start a scan in the server tasks.';

  @override
  String get openServerTasks => 'Open server tasks';

  @override
  String savedFilterConflict(String name, String criteria) {
    return 'Not saved: \"$name\" already has its own setting for $criteria, and a saved filter can only hold one. Remove yours, or change the filter in Stash.';
  }

  @override
  String savedFilterUnsupported(String name, String criteria) {
    return '\"$name\": ignored unsupported criteria ($criteria)';
  }

  @override
  String get filter => 'Filter';

  @override
  String get filterScenes => 'Filter scenes';

  @override
  String get filterImages => 'Filter images';

  @override
  String get filterTagsAllOf => 'Tags (all of)';

  @override
  String get searchTags => 'Search tags';

  @override
  String get minimumRating => 'Minimum rating';

  @override
  String get ratingAny => 'Any';

  @override
  String get duration => 'Duration';

  @override
  String get quality => 'Quality';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get playbackFailed => 'Couldn\'t play this video';

  @override
  String get otherQuality => 'Other quality';

  @override
  String get sortRecentlyAdded => 'Recently added';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortShuffle => 'Shuffle';

  @override
  String get sortTopRated => 'Top rated';

  @override
  String get sortLongest => 'Longest';

  @override
  String get sortShortest => 'Shortest';

  @override
  String get sortMostPlayed => 'Most played';

  @override
  String get sortRecentlyWatched => 'Recently watched';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String get sortGroupOrder => 'Group order';

  @override
  String get sortName => 'Name';

  @override
  String get sortMostScenes => 'Most scenes';

  @override
  String get sortFavorites => 'Favorites';

  @override
  String get sortFileName => 'File name';

  @override
  String get sortMostImages => 'Most images';

  @override
  String get durationAny => 'Any length';

  @override
  String get durationShort => 'Under 10 min';

  @override
  String get durationMedium => '10–30 min';

  @override
  String get durationLong => 'Over 30 min';

  @override
  String get resolutionAny => 'Any quality';

  @override
  String galleriesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString galleries',
      one: '1 gallery',
    );
    return '$_temp0';
  }

  @override
  String get galleriesEmpty => 'No galleries yet';

  @override
  String get galleriesEmptyHint =>
      'Add image folders or zip files to your Stash library.';

  @override
  String get edit => 'Edit';

  @override
  String get groupsEmpty => 'No groups yet';

  @override
  String get groupsEmptyHint => 'Groups need Stash v0.27 or newer.';

  @override
  String groupLoadFailed(String error) {
    return 'Couldn\'t load the group: $error';
  }

  @override
  String get groupNoScenes => 'This group has no scenes';

  @override
  String get addToGroup => 'Add to group…';

  @override
  String get addToGroupTitle => 'Add to group';

  @override
  String get searchGroups => 'Search groups';

  @override
  String get groupsNoMatch => 'No groups match';

  @override
  String get newGroup => 'New group';

  @override
  String get groupName => 'Group name';

  @override
  String addedToGroup(String group) {
    return 'Added to $group';
  }

  @override
  String removedFromGroup(String group) {
    return 'Removed from $group';
  }

  @override
  String groupUpdateFailed(String error) {
    return 'Couldn\'t change the group: $error';
  }

  @override
  String groupCreateFailed(String error) {
    return 'Couldn\'t create the group: $error';
  }

  @override
  String get playAll => 'Play all';

  @override
  String get imagesEmpty => 'No images yet';

  @override
  String get statsLibrary => 'Library';

  @override
  String get statsScenes => 'Scenes';

  @override
  String get statsImages => 'Images';

  @override
  String get statsGalleries => 'Galleries';

  @override
  String get statsPerformers => 'Performers';

  @override
  String get statsStudios => 'Studios';

  @override
  String get statsTags => 'Tags';

  @override
  String get statsStorage => 'Storage';

  @override
  String get statsTotalSize => 'Total size';

  @override
  String get statsAverageScene => 'Average scene';

  @override
  String get statsWatching => 'Watching';

  @override
  String get statsPlays => 'Plays';

  @override
  String get statsWatchTime => 'Watch time';

  @override
  String get statsScenesWatched => 'Scenes watched';

  @override
  String get statsOCount => 'O-count';

  @override
  String get statsWatchHistory => 'Watch history';

  @override
  String get statsChartWeeks => '12 weeks';

  @override
  String get statsChartDays => '30 days';

  @override
  String get statsPlaysPerWeek => 'Plays per week';

  @override
  String get statsPlaysPerDay => 'Plays per day';

  @override
  String get statsChartTotal => 'Total';

  @override
  String get statsChartAverage => 'Average';

  @override
  String statsAveragePerWeek(String average) {
    return '$average per week';
  }

  @override
  String statsAveragePerDay(String average) {
    return '$average per day';
  }

  @override
  String statsChartSummaryWeek(int count, String average) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays this week, $average on average',
      one: '1 play this week, $average on average',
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
      other: '$countString plays today, $average on average',
      one: '1 play today, $average on average',
    );
    return '$_temp0';
  }

  @override
  String statsChartWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String statsChartBar(String period, String plays) {
    return '$period: $plays';
  }

  @override
  String get statsChartEmpty => 'No plays in this period';

  @override
  String get statsChartPlaysNote =>
      'Stash keeps the watch time per scene, not per play, so the chart counts plays.';

  @override
  String statsChartTruncated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Based on the $countString most recently played scenes.';
  }

  @override
  String get watchLaterEmpty => 'Nothing saved yet';

  @override
  String get watchLaterEmptyHint =>
      'Tap \"Later\" on a scene to watch it afterwards.';

  @override
  String get watchLaterDeviceOnly =>
      'Saved on this device only, not on the server.';

  @override
  String favoriteUpdateFailed(String error) {
    return 'Couldn\'t update favorite: $error';
  }

  @override
  String get favorited => 'Favorited';

  @override
  String get favorite => 'Favorite';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String ageYears(int age) {
    return '$age years';
  }

  @override
  String get performersTitle => 'Performers';

  @override
  String get performersEmpty => 'No performers found';

  @override
  String partOf(String name) {
    return 'Part of $name';
  }

  @override
  String get includeSubStudios => 'Include sub-studios';

  @override
  String get subStudios => 'Sub-studios';

  @override
  String get studiosTitle => 'Studios';

  @override
  String get studiosEmpty => 'No studios yet';

  @override
  String get studiosEmptyHint =>
      'Studios appear here once scenes in Stash have one.';

  @override
  String get newPerformer => 'New performer';

  @override
  String get newStudio => 'New studio';

  @override
  String get newTag => 'New tag';

  @override
  String get name => 'Name';

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String tagCreateFailed(String error) {
    return 'Couldn\'t create tag: $error';
  }

  @override
  String tagsSaveFailed(String error) {
    return 'Couldn\'t save tags: $error';
  }

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsEmpty => 'No tags yet';

  @override
  String get tagAddOrCreate => 'Add or create a tag';

  @override
  String tagCreate(String name) {
    return 'Create #$name';
  }

  @override
  String get tagsSave => 'Save tags';

  @override
  String get tagsEmptyHint => 'Create one with \"New tag\".';

  @override
  String get search => 'Search';

  @override
  String get continueWatching => 'Continue watching';

  @override
  String get newFromFavorites => 'New from favorites';

  @override
  String get subscriptionsEmpty => 'No favorites yet';

  @override
  String get subscriptionsEmptyHint =>
      'Mark performers as favorites to see their newest scenes here.';

  @override
  String performerHasNewScenes(String name) {
    return '$name, new scenes';
  }

  @override
  String get subscriptionsAll => 'All';

  @override
  String get subscriptionsAllLabel => 'All favorites';

  @override
  String get subscriptionsLatest => 'Newest from your favorites';

  @override
  String get scrollToTop => 'Back to top';

  @override
  String get scrollToTopSetting => '\"Back to top\" button';

  @override
  String get scrollToTopSettingSubtitle =>
      'Shows a button to jump back to the top of long lists';

  @override
  String get subscriptionsShowAll => 'Show all';

  @override
  String get subscriptionsViewChannel => 'View channel';

  @override
  String subscriptionsPerformerEmpty(String name) {
    return 'No videos with $name yet';
  }

  @override
  String get subscriptionsSelectHint =>
      'Tap to show only their videos, hold to open the channel';

  @override
  String newSinceLastVisit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new videos since your last visit',
      one: '1 new video since your last visit',
    );
    return '$_temp0';
  }

  @override
  String get newSinceLastVisitTitle => 'New since your last visit';

  @override
  String get newSinceLastVisitEmpty => 'Nothing new since your last visit';

  @override
  String get randomScene => 'Play a random scene';

  @override
  String get randomSceneNone => 'There are no scenes to pick from';

  @override
  String get searchHint => 'Search Stash';

  @override
  String searchNoScenes(String term) {
    return 'No scenes match \"$term\"';
  }

  @override
  String get searchNoScenesHint => 'Try other words or check the spelling.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clear => 'Clear';

  @override
  String get remove => 'Remove';

  @override
  String get popularTags => 'Popular tags';

  @override
  String get seeAll => 'See all';

  @override
  String get searchIntro =>
      'Search scenes, images, galleries, performers and studios';

  @override
  String get addServer => 'Add server';

  @override
  String get addServerTitle => 'Add a server';

  @override
  String get connectToStash => 'Connect to Stash';

  @override
  String get loginIntro =>
      'Enter the address of your Stash server, e.g. 192.168.1.10. Without a port, Stash\'s default port 9999 is tried too.';

  @override
  String get savedServers => 'Saved servers';

  @override
  String get orAddAnotherServer => 'Or add another server';

  @override
  String get nameOptional => 'Name (optional)';

  @override
  String get nameHint => 'e.g. Home';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverUrlInvalid => 'Enter a valid http(s) URL';

  @override
  String get apiKeyOptional => 'API key (optional)';

  @override
  String get signInWithPasswordHint =>
      'Instead of an API key. Casting to a TV needs the API key.';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get loginIncomplete => 'Enter username and password.';

  @override
  String get apiKeyRequired => 'Enter the API key.';

  @override
  String get loginAuthTitle => 'This server needs a login';

  @override
  String loginAuthServer(String name, String host) {
    return '$name · $host';
  }

  @override
  String get loginAuthIntro =>
      'Sign in with an API key or with your Stash username and password.';

  @override
  String get loginMethodPassword => 'Username & password';

  @override
  String get apiKeyWhere =>
      'You find it in Stash under Settings → Security → API key.';

  @override
  String get signIn => 'Sign in';

  @override
  String get changeServerAddress => 'Change address';

  @override
  String get connect => 'Connect';

  @override
  String get tryDemo => 'Try the demo';

  @override
  String get tryDemoHint =>
      'No Stash server at hand? Explore the app with sample videos from Big Buck Bunny, the open movie by the Blender Foundation (CC BY 3.0).';

  @override
  String get demoServerName => 'Demo';

  @override
  String removeServerTitle(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get removeServerBody =>
      'Its URL and API key, watch later list and search history are removed from this device.';

  @override
  String get servers => 'Servers';

  @override
  String get serverOptions => 'Server options';

  @override
  String get rename => 'Rename';

  @override
  String get renameServer => 'Rename server';

  @override
  String get save => 'Save';

  @override
  String get castDevice => 'Cast device';

  @override
  String get cast => 'Cast';

  @override
  String castingTo(String device) {
    return 'Casting to $device';
  }

  @override
  String get stopCasting => 'Stop casting';

  @override
  String get castTo => 'Cast to';

  @override
  String get castSearching => 'Searching for devices…';

  @override
  String get castSearchingHint =>
      'Chromecast and the phone must be on the same Wi-Fi.';

  @override
  String castConnectFailed(String device, String error) {
    return 'Couldn\'t connect to $device: $error';
  }

  @override
  String castPlayFailed(String device, String error) {
    return 'Couldn\'t play on $device: $error';
  }

  @override
  String get backToPreviousVideo => 'Back to the previous video';

  @override
  String get forwardToNextVideo => 'Forward to the next video';

  @override
  String get minimize => 'Minimize';

  @override
  String get back10 => 'Back 10 s';

  @override
  String get forward10 => 'Forward 10 s';

  @override
  String seekForwardSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Forward $count seconds',
      one: 'Forward 1 second',
    );
    return '$_temp0';
  }

  @override
  String seekBackSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Back $count seconds',
      one: 'Back 1 second',
    );
    return '$_temp0';
  }

  @override
  String get seekBar => 'Seek bar';

  @override
  String seekBarValue(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get previousScene => 'Previous scene';

  @override
  String get nextScene => 'Next scene';

  @override
  String get navBarTitle => 'Navigation bar';

  @override
  String navBarIntro(int max) {
    return 'Choose up to $max tabs and drag them into order. The first tab opens when the app starts.';
  }

  @override
  String get navBarAlwaysShown => 'Always shown';

  @override
  String navBarAtLeast(int count) {
    return 'At least $count tabs';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionServer => 'Server';

  @override
  String stashVersion(String version) {
    return 'Stash $version';
  }

  @override
  String get unknownVersion => 'unknown version';

  @override
  String get notReachable => 'Not reachable';

  @override
  String get checking => 'Checking…';

  @override
  String get switchServer => 'Switch server';

  @override
  String get apiKey => 'API key';

  @override
  String get notSet => 'Not set';

  @override
  String get isSet => 'Set';

  @override
  String get serverAccess => 'API key or login';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get accentColor => 'Accent color';

  @override
  String accentColorLabel(String name) {
    return '$name accent color';
  }

  @override
  String get colorRed => 'Red';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorAmber => 'Amber';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get sectionPlayback => 'Playback';

  @override
  String get preferredQuality => 'Preferred quality';

  @override
  String get qualityOriginal => 'Original';

  @override
  String get preferredQualityHint =>
      'Used when a scene offers it, otherwise the next lower one. Smaller videos play their original file. Also changes with HD in the player.';

  @override
  String qualitySummary(String quality) {
    return 'Quality: $quality';
  }

  @override
  String get sectionPrivacy => 'Privacy & security';

  @override
  String get removeThisServer => 'Remove this server';

  @override
  String get lockImmediately => 'Immediately';

  @override
  String lockAfterMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSubtitle => 'Ask for a PIN when opening the app';

  @override
  String get appLockOnSummary => 'App lock on';

  @override
  String get appLockOffSummary => 'App lock off';

  @override
  String get unlockBiometric => 'Unlock with Face ID / fingerprint';

  @override
  String get lockNow => 'Lock';

  @override
  String get changePin => 'Change PIN';

  @override
  String get hideInSwitcher => 'Hide in app switcher';

  @override
  String get hideInSwitcherSubtitle =>
      'Covers the app in the recent apps view. On Android this also blocks screenshots.';

  @override
  String get appIcon => 'App icon';

  @override
  String get appIconHint =>
      'On Android the name on the home screen changes too and the launcher may need a moment. On iOS only the icon changes and the system shows a confirmation.';

  @override
  String appIconFailed(String error) {
    return 'Couldn\'t change the icon: $error';
  }

  @override
  String get appIconStash => 'StashTube';

  @override
  String get appIconNotes => 'Notes';

  @override
  String get appIconCalculator => 'Calculator';

  @override
  String get unlockReason => 'Unlock StashTube';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get choosePin => 'Choose a PIN';

  @override
  String get repeatPin => 'Repeat the PIN';

  @override
  String get enterYourPin => 'Enter your PIN';

  @override
  String get streamOriginal => 'Original file';

  @override
  String get streamAdaptive => 'Adaptive streaming';

  @override
  String get streamTranscoded => 'Transcoded – seeking may be limited';

  @override
  String get noAlternativeStreams => 'No alternative streams available';

  @override
  String get streamsLoadFailed => 'Couldn\'t load streams';

  @override
  String get chapters => 'Markers';

  @override
  String get close => 'Close';

  @override
  String get upNextEmpty => 'Nothing else to watch here';

  @override
  String moreFrom(String name) {
    return 'More from $name';
  }

  @override
  String get upNext => 'Up next';

  @override
  String queuePosition(int position, int count) {
    return '$position / $count';
  }

  @override
  String queuePositionSemantics(int position, int count) {
    return 'Scene $position of $count';
  }

  @override
  String get addTags => 'Add tags';

  @override
  String get editTags => 'Edit tags';

  @override
  String get showMore => '...more';

  @override
  String moreTags(int count) {
    return '+$count';
  }

  @override
  String moreTagsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more tags',
      one: '1 more tag',
    );
    return '$_temp0';
  }

  @override
  String get showDescription => 'Show description';

  @override
  String get sceneDescription => 'Description';

  @override
  String get noDescription => 'No description';

  @override
  String saveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String get removeRating => 'Remove rating';

  @override
  String get rateScene => 'Rate';

  @override
  String get rateThisPerformer => 'Rate this performer';

  @override
  String get rateThisStudio => 'Rate this studio';

  @override
  String get rateThisScene => 'Rate this scene';

  @override
  String ratingButtonSemantics(String rating) {
    return 'Rating: $rating';
  }

  @override
  String rateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rate $count stars',
      one: 'Rate 1 star',
    );
    return '$_temp0';
  }

  @override
  String get ratingLabel => 'Rating';

  @override
  String ratingValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of 5 stars',
      one: '1 of 5 stars',
      zero: 'No rating',
    );
    return '$_temp0';
  }

  @override
  String get addO => 'Add O';

  @override
  String oCountValue(int count) {
    return 'O-count: $count';
  }

  @override
  String oCounterLabel(int count) {
    return 'O · $count';
  }

  @override
  String oCounterSemantics(int count) {
    return 'O-counter: $count';
  }

  @override
  String get oCounterTitle => 'O-counter';

  @override
  String get removeO => 'Remove one O';

  @override
  String get undo => 'Undo';

  @override
  String get editSceneDetails => 'Edit scene details';

  @override
  String get marker => 'Marker';

  @override
  String get addMarkerHere => 'Add a marker at the current position';

  @override
  String markerAdded(String time) {
    return 'Marker added at $time';
  }

  @override
  String markerAddFailed(String error) {
    return 'Couldn\'t add marker: $error';
  }

  @override
  String addMarkerAt(String time) {
    return 'Add marker at $time';
  }

  @override
  String get titleOptional => 'Title (optional)';

  @override
  String get primaryTagRequired => 'Primary tag (required)';

  @override
  String get addMarker => 'Add marker';

  @override
  String markerRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String markerRangeWithLength(String range, String length) {
    return '$range · $length';
  }

  @override
  String get markerEndOptional => 'End (optional)';

  @override
  String get markerEndSet => 'Set end to current position';

  @override
  String get markerEndEarlier => 'End 5 seconds earlier';

  @override
  String get markerEndLater => 'End 5 seconds later';

  @override
  String get markerEndClear => 'Remove end';

  @override
  String get markerEndInvalid => 'The end must be after the start.';

  @override
  String get saved => 'Saved';

  @override
  String get later => 'Later';

  @override
  String get exitFullscreen => 'Exit fullscreen';

  @override
  String get fullscreen => 'Fullscreen';

  @override
  String get subtitles => 'Subtitles';

  @override
  String get subtitlesOff => 'Off';

  @override
  String get captionUnknownLanguage => 'Unknown language';

  @override
  String get clearField => 'Clear';

  @override
  String get searchStudios => 'Search studios';

  @override
  String get searchPerformers => 'Search performers';

  @override
  String get searchImages => 'Search images';

  @override
  String get imagesNoMatch => 'No images match the search or filters.';

  @override
  String get done => 'Done';

  @override
  String get editScene => 'Edit scene';

  @override
  String get fieldCover => 'Cover';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDetails => 'Details';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldStudio => 'Studio';

  @override
  String get fieldPerformers => 'Performers';

  @override
  String get organized => 'Organized';

  @override
  String get organizedSubtitle => 'Metadata is complete';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderTransFemale => 'Trans female';

  @override
  String get genderTransMale => 'Trans male';

  @override
  String get genderIntersex => 'Intersex';

  @override
  String get genderNonBinary => 'Non-binary';

  @override
  String get nameRequired => 'A name is required';

  @override
  String get editPerformer => 'Edit performer';

  @override
  String get fieldImage => 'Image';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldDisambiguation => 'Disambiguation';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldBirthdate => 'Birthdate';

  @override
  String get fieldCountryCode => 'Country code';

  @override
  String get countryCodeHint => 'e.g. DE';

  @override
  String get editStudio => 'Edit studio';

  @override
  String get fieldLogo => 'Logo';

  @override
  String get fieldParentStudio => 'Parent studio';

  @override
  String get studioOwnParent => 'A studio can\'t be its own parent';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get editTag => 'Edit tag';

  @override
  String get fieldDescription => 'Description';

  @override
  String get editGallery => 'Edit gallery';

  @override
  String get invalidUrl => 'That is not a valid URL';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get fromUrl => 'From URL';

  @override
  String get keepCurrentImage => 'Keep current image';

  @override
  String get imageFromUrl => 'Image from URL';

  @override
  String get use => 'Use';

  @override
  String get enterFullUrl => 'Enter a full URL, e.g. https://…';

  @override
  String get urls => 'URLs';

  @override
  String get removeUrl => 'Remove URL';

  @override
  String get addUrl => 'Add URL';

  @override
  String errorUnreachable(String detail) {
    return 'Could not reach the server: $detail';
  }

  @override
  String get connectionLostTitle => 'Server not reachable';

  @override
  String connectionLostBody(String server) {
    return '$server doesn\'t answer. Are you outside your home network?';
  }

  @override
  String get errorUnauthorized =>
      'Not authorized – check the API key or login.';

  @override
  String get errorInvalidCredentials => 'Wrong username or password.';

  @override
  String errorNotReady(String status) {
    return 'Server is reachable but not ready (status: $status).';
  }

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorNotSaved => 'Nothing was saved.';

  @override
  String get errorLocalNetworkDenied =>
      'StashTube can\'t reach your local network. Allow it in Settings → Privacy & Security → Local Network → StashTube.';

  @override
  String get errorLocalNetworkTitle => 'No access to the local network';

  @override
  String get errorUnreachableTitle => 'Can\'t reach the server';

  @override
  String get errorUnreachableHint =>
      'Check that the server is running and that you\'re in its network or connected to your VPN.';

  @override
  String get errorUnauthorizedTitle => 'Access denied';

  @override
  String get errorUnauthorizedHint =>
      'The server didn\'t accept the API key or login. Check them in the server settings.';

  @override
  String get errorInvalidCredentialsTitle => 'Sign-in failed';

  @override
  String get errorNotReadyTitle => 'Server not ready';

  @override
  String get errorNotReadyHint =>
      'The server is running but not set up yet. Finish its setup in Stash\'s web interface.';

  @override
  String get errorNotFoundTitle => 'Not found';

  @override
  String get errorNotFoundHint =>
      'It may have been deleted or moved on the server.';

  @override
  String get errorServerHint =>
      'The server reported an error. The details may help.';

  @override
  String get errorUnexpectedHint =>
      'Something unexpected happened. Try again, or look at the details.';

  @override
  String get errorShowDetails => 'Details';

  @override
  String get errorHideDetails => 'Hide details';

  @override
  String navBarCount(int count, int max) {
    return '$count of $max tabs chosen';
  }

  @override
  String get fileInfo => 'File info';

  @override
  String fileInfoFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File info ($count files)',
      one: 'File info',
    );
    return '$_temp0';
  }

  @override
  String get fileName => 'File';

  @override
  String get filePath => 'Path';

  @override
  String get fileSize => 'Size';

  @override
  String get fileFormat => 'Format';

  @override
  String get fileResolution => 'Resolution';

  @override
  String get fileDuration => 'Duration';

  @override
  String get fileVideoCodec => 'Video codec';

  @override
  String get fileAudioCodec => 'Audio codec';

  @override
  String get fileFrameRate => 'Frame rate';

  @override
  String get fileBitRate => 'Bit rate';

  @override
  String get fileModified => 'Modified';

  @override
  String imageVideoLabel(String title, String duration) {
    return 'Video: $title, $duration';
  }

  @override
  String get imageVideoMute => 'Mute';

  @override
  String get imageVideoUnmute => 'Unmute';

  @override
  String get imageVideoPlay => 'Play';

  @override
  String get imageVideoPause => 'Pause';

  @override
  String get imagesPlayAsShorts => 'Play as shorts';

  @override
  String get imagesClips => 'Clips';

  @override
  String get imageInfo => 'Image info';

  @override
  String get imagePhotographer => 'Photographer';

  @override
  String get imageDimensions => 'Dimensions';

  @override
  String get imageOCounter => 'O-counter';

  @override
  String get imageTags => 'Tags';

  @override
  String get imageGalleries => 'Galleries';

  @override
  String get imageCreated => 'Added';

  @override
  String get imageUpdated => 'Updated';

  @override
  String get copyPath => 'Copy path';

  @override
  String get pathCopied => 'Path copied';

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
  String get shortsSettings => 'Shorts settings';

  @override
  String get shortsTags => 'Preferred tags';

  @override
  String get shortsTagsHint =>
      'Videos with one of these tags show up more often.';

  @override
  String get shortsOnlyTags => 'Only these tags';

  @override
  String get shortsOnlyTagsHint => 'Leave out videos without any of the tags';

  @override
  String get shortsModeShorts => 'Shorts';

  @override
  String get shortsModeLoops => 'Loops';

  @override
  String get shortsModeSemantics => 'Shorts or loops';

  @override
  String get shortsLoopsHint =>
      'Loops play scene markers, each one repeating on its own; the tags and \"portrait only\" apply to them, the length doesn\'t.';

  @override
  String get shortsMaxLength => 'Maximum length';

  @override
  String get shortsLengthOneMinute => 'Up to 1 min';

  @override
  String get shortsLengthThreeMinutes => 'Up to 3 min';

  @override
  String get shortsLengthTenMinutes => 'Up to 10 min';

  @override
  String get shortsMaxLengthHint =>
      'Only for videos: a marker plays its marked part.';

  @override
  String get shortsPortraitOnly => 'Portrait videos only';

  @override
  String shortMarkerSemantics(String title) {
    return 'Marker: $title';
  }

  @override
  String get shortsEmpty => 'No shorts found';

  @override
  String get shortsEmptyHint =>
      'Shorts are short portrait videos. Try a longer maximum length or other tags.';

  @override
  String get shortsFullVideo => 'Full video';

  @override
  String get sectionSceneCards => 'Video cards';

  @override
  String get sectionPreviewsCards => 'Previews & cards';

  @override
  String get cardChannel => 'Channel on cards';

  @override
  String get cardChannelStudio => 'Studio';

  @override
  String get cardChannelPerformers => 'Performers';

  @override
  String get thumbnailFit => 'Thumbnails';

  @override
  String get thumbnailFitWhole => 'Show whole';

  @override
  String get thumbnailFitFill => 'Fill (crop)';

  @override
  String get cardShowPlays => 'Show plays';

  @override
  String get cardShowRating => 'Show rating';

  @override
  String get shortsRate => 'Rate';

  @override
  String get mute => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get moreActions => 'More';

  @override
  String get fastForward2x => '2× speed';

  @override
  String get gestureTipsTitle => 'Player gestures';

  @override
  String gestureTipDoubleTap(int seconds) {
    return 'Double-tap left or right: $seconds s back/forward, keep tapping to skip further';
  }

  @override
  String get gestureTipHold => 'Hold: 2× speed';

  @override
  String get gestureTipPinch => 'Pinch: zoom';

  @override
  String get gestureTipSwipeDown => 'Swipe down: minimize';

  @override
  String get gestureTipsDone => 'Got it';

  @override
  String get showGestureTipsAgain => 'Show gesture tips again';

  @override
  String get showGestureTipsAgainSubtitle =>
      'The next time the player\'s controls appear';

  @override
  String get sectionDoubleTapSeek => 'Double-tap to seek';

  @override
  String get doubleTapSeek => 'Double-tap seeking';

  @override
  String get doubleTapSeekSubtitle =>
      'Double-tap the left or right side of the video. Off: a tap shows the controls right away.';

  @override
  String get seekStep => 'Skip by';

  @override
  String get seekCumulative => 'Keep tapping to skip further';

  @override
  String seekSequenceExample(String totals) {
    return 'In total: $totals s …';
  }

  @override
  String get lockTouch => 'Lock screen';

  @override
  String get touchLocked => 'Screen locked';

  @override
  String get holdToUnlock => 'Hold to unlock';

  @override
  String get unlockTouch => 'Unlock';

  @override
  String get unknownStudio => 'Unknown studio';

  @override
  String get unknownPerformer => 'Unknown performer';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get speedNormal => 'Normal';

  @override
  String get zoomOriginal => 'Original';

  @override
  String get zoomFill => 'Fill';

  @override
  String speedValue(double rate) {
    final intl.NumberFormat rateNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rateString = rateNumberFormat.format(rate);

    return '$rateString×';
  }

  @override
  String get editServer => 'Edit server';

  @override
  String get statsAndServer => 'Stats & server';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get airPlayHint => 'Apple TV and AirPlay TVs';

  @override
  String get moreViews => 'More views';

  @override
  String get tabYou => 'You';

  @override
  String get colorStashTube => 'StashTube';

  @override
  String get searchScenes => 'Search scenes';

  @override
  String get searchGalleries => 'Search galleries';

  @override
  String searchNoResults(String term) {
    return 'Nothing matches \"$term\"';
  }

  @override
  String searchFor(String text) {
    return 'Search for $text';
  }

  @override
  String get searchFillIn => 'Fill in';

  @override
  String searchFillInText(String text) {
    return 'Fill in $text';
  }

  @override
  String searchRemoveFromHistory(String text) {
    return 'Remove $text from recent searches';
  }

  @override
  String get searchGoTo => 'Go to';

  @override
  String get searchOtherAreas => 'Search other areas';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchFiltersActiveHint => 'Active filters may hide results.';

  @override
  String get pictureInPicture => 'Picture-in-picture';

  @override
  String get pipUnavailable =>
      'Picture-in-picture isn\'t available for this video.';

  @override
  String get autoPip => 'Picture-in-picture when leaving the app';

  @override
  String get autoPipSubtitle => 'A playing video continues in a small window.';

  @override
  String get backgroundPlayback => 'Background playback';

  @override
  String get backgroundPlaybackSubtitle =>
      'The sound keeps playing while the app is in the background.';

  @override
  String nextVideoIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Next video in $_temp0';
  }

  @override
  String get playNow => 'Play now';

  @override
  String get saveStill => 'Save current frame';

  @override
  String get stillSaved => 'Frame saved to your photos.';

  @override
  String get stillNotSaved => 'The frame could not be saved.';

  @override
  String get bufferFully => 'Buffer fully before playing';

  @override
  String get bufferFullySubtitle =>
      'Playback starts once the whole video is loaded. Needs memory and time on long videos; the play button starts it sooner.';

  @override
  String performerShorts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shorts',
      one: '1 short',
    );
    return '$_temp0';
  }

  @override
  String get channelTabVideos => 'Videos';

  @override
  String get channelTabShorts => 'Shorts';

  @override
  String get channelTabMarkers => 'Markers';

  @override
  String get channelTabImages => 'Images';

  @override
  String get channelTabGalleries => 'Galleries';

  @override
  String get channelTabAbout => 'About';

  @override
  String get channelAboutEmpty => 'Nothing here yet';

  @override
  String get channelLinks => 'Links';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get openLink => 'Open link';

  @override
  String openLinkFailed(String url) {
    return 'Couldn\'t open $url';
  }

  @override
  String get openInStash => 'Open in Stash';

  @override
  String get fieldAliases => 'Also known as';

  @override
  String get fieldDeathDate => 'Died';

  @override
  String get fieldCountry => 'Country';

  @override
  String get fieldEthnicity => 'Ethnicity';

  @override
  String get fieldHairColor => 'Hair color';

  @override
  String get fieldEyeColor => 'Eye color';

  @override
  String get fieldHeight => 'Height';

  @override
  String get fieldWeight => 'Weight';

  @override
  String get fieldMeasurements => 'Measurements';

  @override
  String get fieldCareer => 'Career';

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
  String get themeWelcomeTitle => 'Choose your look';

  @override
  String get themeWelcomeText =>
      'Light or dark, and an accent color. You can change this anytime in the settings.';

  @override
  String get lockScreenControls => 'Show on the lock screen';

  @override
  String get lockScreenControlsSubtitle =>
      'Title, picture and controls on the lock screen and in the notification. Leave off for discretion.';

  @override
  String get libraryMarkers => 'Markers';

  @override
  String get markersEmpty => 'No markers yet';

  @override
  String get markersEmptyHint => 'Mark a moment in the player with \"Marker\".';

  @override
  String get markersPlayAsShorts => 'Play as loops';

  @override
  String get markerPlayAsShort => 'Play as loop';

  @override
  String get markerMoreOptions => 'Marker options';

  @override
  String markersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markers',
      one: '1 marker',
    );
    return '$_temp0';
  }

  @override
  String get hideInSwitcherLocked => 'Always on while the app lock is on.';

  @override
  String get haptics => 'Haptic feedback';

  @override
  String get hapticsOff => 'Off';

  @override
  String get hapticsLight => 'Light';

  @override
  String get hapticsNormal => 'Normal';

  @override
  String get feedPreviews => 'Play previews in lists';

  @override
  String get previewsOffSummary => 'Previews off';

  @override
  String get feedPreviewsSubtitle =>
      'The first fully shown video plays a short preview.';

  @override
  String get feedPreviewDelay => 'Preview starts after';

  @override
  String secondsValue(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get markerPreviews => 'Play marker previews';

  @override
  String get markerPreviewsSubtitle =>
      'Markers loop a short clip instead of a still frame.';

  @override
  String get previewsWifiOnly => 'Only on Wi-Fi';

  @override
  String get previewsWifiOnlySubtitle => 'No previews play on mobile data.';

  @override
  String get previewsHint =>
      'Previews need Stash\'s animated (WebP) previews, which it doesn\'t create by default. Generate them in Stash under Settings → Tasks → Generate with \"Animated image previews\" and \"Marker animated image previews\".';

  @override
  String get sectionAbout => 'About';

  @override
  String get appVersion => 'Version';

  @override
  String appVersionValue(String version, String build) {
    return '$version (build $build)';
  }

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get openSourceLicensesSubtitle =>
      'Licenses of the packages StashTube uses';

  @override
  String get aboutLegalese =>
      'A client for Stash servers. Not affiliated with the Stash project.';

  @override
  String get feedbackTitle => 'Feedback and bugs';

  @override
  String get feedbackSubtitle => 'Report a bug or share an idea on GitHub';

  @override
  String get helpGuideTitle => 'Help and guide';

  @override
  String get helpGuideSubtitle => 'How to use StashTube, on the website';

  @override
  String get websiteTitle => 'Website';

  @override
  String get websiteSubtitle => 'Downloads and documentation';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'What the app stores and sends';

  @override
  String get pinTooManyAttempts => 'Too many wrong PINs.';

  @override
  String pinTryAgainIn(String time) {
    return 'Try again in $time.';
  }

  @override
  String get insecureConnectionTitle => 'Unencrypted connection';

  @override
  String insecureConnectionBody(String host) {
    return '$host is outside your home network and is reached over plain HTTP. Your API key or password and everything you watch can be read along the way. Use https:// or a VPN.';
  }

  @override
  String get connectAnyway => 'Connect anyway';

  @override
  String get castApiKeyHint =>
      'While casting, the cast device receives the stream address including your API key. Other devices on this Wi-Fi may be able to read it.';

  @override
  String get serverTasks => 'Server tasks';

  @override
  String get serverTasksSubtitle => 'Scan, generate, check previews';

  @override
  String get sectionPreviewCheck => 'Previews on the server';

  @override
  String get previewCheckAnimated => 'Animated previews (WebP)';

  @override
  String get previewCheckVideo => 'Video previews (MP4)';

  @override
  String get previewCheckMarkers => 'Marker previews (WebP)';

  @override
  String previewCheckFound(int found, int checked) {
    return 'Found for $found of $checked random samples';
  }

  @override
  String get previewCheckNothing => 'No scenes to check';

  @override
  String get previewCheckMissingHint =>
      'Lists and markers play the animated previews, which Stash doesn\'t create by default. Generate them here, or switch the preview format to video in the settings.';

  @override
  String get generateAnimatedPreviews => 'Generate animated previews';

  @override
  String get checkAgain => 'Check again';

  @override
  String get sectionTasks => 'Tasks';

  @override
  String get taskScan => 'Scan library';

  @override
  String get taskScanSubtitle => 'Finds new and changed files';

  @override
  String get taskGenerate => 'Generate';

  @override
  String get taskGenerateSubtitle =>
      'Previews, sprites, covers and more for files that lack them';

  @override
  String get taskAutoTag => 'Auto tag';

  @override
  String get taskAutoTagSubtitle =>
      'Assigns performers, studios and tags named in file paths';

  @override
  String get taskClean => 'Clean';

  @override
  String get taskCleanSubtitle =>
      'Removes entries of files that no longer exist';

  @override
  String get taskCleanConfirm =>
      'Remove the entries of missing files from the library? Their ratings, play counts and markers are lost.';

  @override
  String get taskScanGenerates => 'Also create for new files';

  @override
  String get startTask => 'Start';

  @override
  String get taskStarted => 'Task started on the server';

  @override
  String taskFinishedNamed(String task) {
    return 'Finished: $task';
  }

  @override
  String taskFailedNamed(String task) {
    return 'Failed: $task';
  }

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get systemNotifications => 'System notifications';

  @override
  String get systemNotificationsSubtitle =>
      'Tells you when a server task you started ends while StashTube is in the background. Only while the system keeps the app running: Android ends it after a while, iOS pauses it soon after you leave it.';

  @override
  String get discreetNotifications => 'Discreet notifications';

  @override
  String get discreetNotificationsSubtitle =>
      'Only “StashTube” and a neutral text, without task or server names. Hidden on the lock screen.';

  @override
  String get notificationsDenied => 'Notifications not allowed';

  @override
  String get notificationsDeniedBody =>
      'StashTube may not show notifications. Allow them in the system settings, then switch them on here again.';

  @override
  String get notificationTaskFinished => 'A task has finished';

  @override
  String get notificationTaskFailed => 'A task has failed';

  @override
  String get sectionJobs => 'Running tasks';

  @override
  String get noJobs => 'No tasks running';

  @override
  String get stopJob => 'Stop task';

  @override
  String get jobReady => 'Waiting';

  @override
  String get jobRunning => 'Running';

  @override
  String get jobFinished => 'Finished';

  @override
  String get jobStopping => 'Stopping';

  @override
  String get jobCancelled => 'Cancelled';

  @override
  String get jobFailed => 'Failed';

  @override
  String get optionRescan => 'Rescan unchanged files';

  @override
  String get optionCovers => 'Covers';

  @override
  String get optionPreviews => 'Video previews (MP4)';

  @override
  String get optionImagePreviews => 'Animated previews (WebP)';

  @override
  String get optionSprites => 'Seek bar thumbnails (sprites)';

  @override
  String get optionMarkers => 'Marker previews (MP4)';

  @override
  String get optionMarkerImagePreviews => 'Marker animated previews (WebP)';

  @override
  String get optionMarkerScreenshots => 'Marker screenshots';

  @override
  String get optionPhashes => 'Perceptual hashes (duplicates)';

  @override
  String get previewSource => 'Preview format';

  @override
  String get previewSourceAnimated => 'Animated image (WebP)';

  @override
  String get previewSourceVideo => 'Video (MP4)';

  @override
  String get previewSourceVideoHint =>
      'Video previews use the phone\'s video decoder and play smoothly; each one opens a short-lived video player of its own. Animated images are decoded frame by frame and can stutter with large previews. Markers keep playing the WebP previews.';

  @override
  String get previewsOnServer => 'Check previews on the server';

  @override
  String get previewsOnServerSubtitle =>
      'Whether Stash has created them, and generate missing ones';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introDone => 'Let\'s go';

  @override
  String introProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get introTour => 'App tour';

  @override
  String get introTourSubtitle =>
      'How StashTube works: player, shorts and loops, library';

  @override
  String get introWelcomeTitle => 'Welcome to StashTube';

  @override
  String get introWelcomeText =>
      'Your Stash library, browsed like YouTube. Home shows new and random scenes with filters and sort chips; search finds scenes, images, galleries, performers and studios in one place.';

  @override
  String get introPlayerTitle => 'The player';

  @override
  String get introPlayerText =>
      'Tap a video to play it; swipe the player down to keep it running in the mini bar. Double-tap the left or right of the video to skip, hold it for 2× speed, pinch to zoom. Open another video from \"Up next\" and the arrows beside play take you back and forth between them.';

  @override
  String get introShortsTitle => 'Shorts and loops';

  @override
  String get introShortsText =>
      'The Shorts tab has two feeds, switched at its top: Shorts are short (portrait) videos to swipe through. Loops are scene markers, each repeating on its own like a GIF. The tune button picks your favorite tags, the length and \"portrait only\".';

  @override
  String get introLibraryTitle => 'Library and You';

  @override
  String get introLibraryText =>
      'The library holds all scenes, images and galleries. \"You\" collects your history, watch later, groups, markers, performers, studios, tags and stats. Which tabs the bottom bar shows is up to you, in the settings.';

  @override
  String get introFavoritesTitle => 'Favorites and ratings';

  @override
  String get introFavoritesText =>
      'Mark performers and studios as favorites and rate them and your scenes with stars. Favorites get their own feed, and long-pressing a tile or tapping its ⋮ shows more actions. You can also edit metadata and create performers, studios, tags and groups.';

  @override
  String get introSettingsTitle => 'Make it yours';

  @override
  String get introSettingsText =>
      'Your avatar at the top right switches servers and opens the settings: app lock, previews, how thumbnails fit, haptics, playback and more. This tour is there too, under About.';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String get whatsNewDone => 'Got it';

  @override
  String get whatsNewSubtitle => 'What the latest updates brought';

  @override
  String get whatsNew4Title =>
      'Videos in galleries, sticky filters and quicker taps';

  @override
  String get whatsNew4 =>
      'Video files in galleries play in the image viewer, with zoom, double tap to skip and hold for 2×; wide clips turn with the phone.\nPlay a gallery\'s clips as shorts, from the grid or the viewer.\nFilter and sort bars stay at the top of every list, and a Back to top button jumps up long lists.\nDouble tap You in the tab bar to switch servers; swipe an image up for its info.\nFavorites: double tap All for all favorite performers, or a performer for their channel.\nTag pages have filters.';

  @override
  String get whatsNew4More =>
      'Double tap to skip: switching sides takes a new double tap.\nThe Back to top button can be turned off in Settings → Appearance.';

  @override
  String get whatsNew3Title =>
      'Back where you were, favorites and a safer app lock';

  @override
  String get whatsNew3 =>
      'Lists keep their place when you turn the phone for fullscreen and come back.\nFavorites: pick All or one performer at the top; a long press opens their channel.\nZooming shows Original and Fill when it snaps, and guide lines where the picture snaps.\nChange the PIN or turn the app lock off with Face ID or your fingerprint, also when you forgot the PIN.\nYour API key and login only go to your server, and a warning shows when a proxy hands out wrong media addresses.';

  @override
  String get whatsNew3More =>
      'The PIN is stored with a much slower hash; your PIN stays the same.\nIf the PIN can\'t be read after a restore, the app stays locked and offers a new PIN with biometrics, or a reset.\nA password in a server address is kept in the device\'s secure storage.\nFewer requests: lists no longer pile up in a cache, and the preview check no longer downloads whole files.';

  @override
  String get whatsNew2Title => 'Subtitles, zoom without black bars and more';

  @override
  String get whatsNew2 =>
      'Subtitles: pick the captions your Stash has for a video; the language is remembered for the next ones.\nPinch to fill the whole screen without black bars; it snaps at full width and in the center, with a light tick.\nDouble tap to skip shows a half disc over the tapped side that fades in and out.\nVideos can buffer fully before they play, and keep position and picture when you come back to the app.\nA countdown before the next video of a queue starts.\nSave the current frame as an image.';

  @override
  String get whatsNew1Title => 'Loops, a new watch page and more';

  @override
  String get whatsNew1 =>
      'New navigation: Home · Shorts · Search · Library · You.\nLoops: scene markers that repeat on their own. Switch at the top of the Shorts tab.\nA new watch page: rating, O-counter, watch later, marker and more in one bar.\nSearch suggestions while you type.\nDouble tap to skip adds up like on YouTube: 5, 10, 20, 30 seconds …\nBack and forward between the videos you opened, with arrows beside play.\nPerformer and studio pages with tabs: videos, shorts, markers, images, galleries, about.\nFavorites: the newest videos of your favorite performers.';

  @override
  String get whatsNew1More =>
      'The You tab gathers history, watch later, groups and markers.\nSkip step and counting can be set in Settings → Playback.\nStars and favorites for performers and studios.\nCreate performers, studios and groups.\n\"Full video\" from a short continues where the short was.\nOn tablets the video sits beside \"Up next\".\nPicture-in-picture opens in the video\'s shape.\nServer tasks: scan, generate, auto tag and clean.\nA check for missing previews.\nA notification when a server task finishes (optional).\nMarkers with a start and an end on newer Stash versions.\n\"New since your last visit\" on the home page.\nClear playback errors with \"Try again\" and \"Change quality\".\nA banner when the server can\'t be reached; loaded lists stay.\nA simpler login: credentials only when the server asks for them.\nImage details behind the (i) button; swipe down to close an image.\nThe dice on the home page plays a random scene.\nWatch time as a chart in the stats.\nA touch lock in fullscreen.\nOn phones the app stays upright; tilting the phone with a wide video turns it into fullscreen.\nWhile a short plays, only its main buttons show and its text fades out; pause for the rest.\nEdit or delete markers with a long press.\nPortrait scenes show whole in thumbnails, or filled (settings).\nA tour of the app (Settings → About).\nSettings sorted into categories.\nFeedback and bugs straight from Settings → About.';

  @override
  String whatsNewShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get whatsNewShowLess => 'Show less';

  @override
  String get markerEdit => 'Edit marker';

  @override
  String markerEditAt(String time) {
    return 'Edit marker at $time';
  }

  @override
  String get markerDelete => 'Delete marker';

  @override
  String get markerDeleteTitle => 'Delete marker?';

  @override
  String markerDeleteConfirm(String title, String time) {
    return '\"$title\" at $time will be removed from the scene.';
  }

  @override
  String get markerDeleteAction => 'Delete';

  @override
  String get markerDeleted => 'Marker deleted';

  @override
  String get markerSaved => 'Marker saved';

  @override
  String get pinLostTitle => 'The PIN is no longer on this device';

  @override
  String get pinLostBody =>
      'The app lock is on, but its PIN couldn\'t be read from the device\'s secure storage, for example after restoring a backup.';

  @override
  String get pinLostBiometricHint =>
      'Unlock with Face ID or your fingerprint to choose a new PIN.';

  @override
  String get pinLostResetHint =>
      'Or reset the app: everything StashTube stored on this device is removed.';

  @override
  String get resetApp => 'Reset app';

  @override
  String get resetAppTitle => 'Reset StashTube?';

  @override
  String get resetAppBody =>
      'All servers, settings, lists and cached images are removed from this device and the app lock is turned off. Nothing changes on your Stash servers.';

  @override
  String get chooseNewPin => 'Choose a new PIN';

  @override
  String get mediaOriginTitle => 'Images and videos may not load';

  @override
  String mediaOriginBody(String media, String server) {
    return 'Stash gives out media addresses on $media, but StashTube connects to $server. Your API key or login only goes to $server, so those requests are sent without it. Behind a reverse proxy, pass on the Host header and set X-Forwarded-Proto.';
  }

  @override
  String get mediaOriginHide => 'Hide';

  @override
  String get delete => 'Delete';

  @override
  String get deleteFilesWarning =>
      'The files are gone for good, not only from Stash.';

  @override
  String get deleteSceneTitle => 'Delete scene?';

  @override
  String deleteScenesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count scenes?',
      one: 'Delete 1 scene?',
    );
    return '$_temp0';
  }

  @override
  String deleteSceneMessage(String title) {
    return '\"$title\" will be removed from Stash, with its markers and generated previews.';
  }

  @override
  String deleteScenesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The $count scenes will be removed from Stash, with their markers and generated previews.',
      one:
          'The scene will be removed from Stash, with its markers and generated previews.',
    );
    return '$_temp0';
  }

  @override
  String deleteSceneFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Also delete the video files from disk',
      one: 'Also delete the video file from disk',
    );
    return '$_temp0';
  }

  @override
  String deleteFailed(String error) {
    return 'Couldn\'t delete: $error';
  }

  @override
  String scenesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes deleted',
      one: 'Scene deleted',
    );
    return '$_temp0';
  }

  @override
  String get deletePerformerTitle => 'Delete performer?';

  @override
  String get deleteStudioTitle => 'Delete studio?';

  @override
  String get deleteTagTitle => 'Delete tag?';

  @override
  String get deleteGroupTitle => 'Delete group?';

  @override
  String get deleteGalleryTitle => 'Delete gallery?';

  @override
  String deleteItemMessage(String name) {
    return '\"$name\" will be removed from Stash. Its scenes stay, without it.';
  }

  @override
  String deleteGalleryMessage(String name) {
    return '\"$name\" will be removed from Stash. Its images stay unless you delete the files too.';
  }

  @override
  String get deleteGalleryFiles =>
      'Also delete the zip, or the folder\'s images, from disk';

  @override
  String deleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get mergeTitle => 'Merge?';

  @override
  String mergeMessage(String names, String into) {
    return '$names will be merged into $into: everything they are on moves to $into, and they are deleted.';
  }

  @override
  String get mergeAction => 'Merge';

  @override
  String mergeFailed(String error) {
    return 'Couldn\'t merge: $error';
  }

  @override
  String merged(int count, String into) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merged $count into $into',
      one: 'Merged 1 into $into',
    );
    return '$_temp0';
  }

  @override
  String get mergePerformersInto => 'Merge other performers into this one';

  @override
  String get mergeTagsInto => 'Merge other tags into this one';

  @override
  String get deletePerformer => 'Delete performer';

  @override
  String get deleteStudio => 'Delete studio';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get deleteGallery => 'Delete gallery';

  @override
  String get deleteScene => 'Delete scene';

  @override
  String get deleteImage => 'Delete image';

  @override
  String get moreOptions => 'More options';

  @override
  String get setCoverFromFrame => 'Use this frame as cover';

  @override
  String get setCoverJob => 'New cover';

  @override
  String get coverGenerating => 'Stash is making the new cover';

  @override
  String get selected => 'Selected';

  @override
  String get notSelected => 'Not selected';

  @override
  String get selectScenes => 'Select';

  @override
  String get selectScenesHint =>
      'To change several scenes at once. Tip: hold a scene.';

  @override
  String get selectionClear => 'Clear selection';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAllLoaded => 'Select all loaded';

  @override
  String get bulkMoreActions => 'More actions';

  @override
  String get bulkRemoveTags => 'Remove tags';

  @override
  String bulkRemoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count',
      zero: 'Remove',
    );
    return '$_temp0';
  }

  @override
  String get bulkNothingToRemove => 'The selected scenes have none.';

  @override
  String get bulkAddPerformers => 'Add performers';

  @override
  String get bulkRemovePerformers => 'Remove performers';

  @override
  String get bulkSetStudio => 'Set studio';

  @override
  String get bulkRate => 'Rate';

  @override
  String bulkRateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rate $count scenes',
      one: 'Rate 1 scene',
    );
    return '$_temp0';
  }

  @override
  String get bulkMarkOrganized => 'Mark as organized';

  @override
  String get bulkMarkUnorganized => 'Mark as not organized';

  @override
  String bulkSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes changed',
      one: '1 scene changed',
    );
    return '$_temp0';
  }

  @override
  String get mergeScenes => 'Merge into one scene';

  @override
  String get mergeScenesHint =>
      'For copies of the same video: one scene with all their files';

  @override
  String get mergeScenesTitle => 'Merge scenes';

  @override
  String get mergeScenesKeep =>
      'Which one to keep? The others\' files, plays and O\'s move to it, and they are deleted.';

  @override
  String deleteScenesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count scenes',
      one: 'Delete scene',
    );
    return '$_temp0';
  }

  @override
  String get editImage => 'Edit image';

  @override
  String get rateThisImage => 'Rate this image';

  @override
  String get setGalleryCover => 'Use as gallery cover';

  @override
  String get galleryCoverSet => 'Gallery cover changed';

  @override
  String get galleryCoverReset => 'Reset cover';

  @override
  String get galleryChapterAddHere => 'Start a chapter here';

  @override
  String galleryChapterNew(int index) {
    return 'New chapter at image $index';
  }

  @override
  String get galleryChapterRename => 'Rename chapter';

  @override
  String get galleryChapters => 'Chapters';

  @override
  String get galleryChapterDelete => 'Delete chapter';

  @override
  String get galleryChapterDeleted => 'Chapter deleted';

  @override
  String galleryChapterAt(String title, int index) {
    return '$title, image $index';
  }

  @override
  String get galleryChaptersHint =>
      'Open an image and choose \"Start a chapter here\" in its menu.';

  @override
  String get deleteImageTitle => 'Delete image?';

  @override
  String deleteImageMessage(String title) {
    return '\"$title\" will be removed from Stash.';
  }

  @override
  String get deleteImageFile => 'Also delete the file from disk';

  @override
  String get imageDeleted => 'Image deleted';

  @override
  String get imageMenu => 'Image options';

  @override
  String get saveFilter => 'Save filter';

  @override
  String get saveAsNew => 'Save as new';

  @override
  String replaceFilter(String name) {
    return 'Replace \"$name\"';
  }

  @override
  String filterSaved(String name) {
    return 'Filter \"$name\" saved';
  }

  @override
  String get renameFilter => 'Rename filter';

  @override
  String get deleteFilter => 'Delete filter';

  @override
  String get deleteFilterTitle => 'Delete filter?';

  @override
  String deleteFilterMessage(String name) {
    return '\"$name\" will be removed, in the web UI too. The scenes stay.';
  }

  @override
  String get savedFilterOptions => 'Rename or delete';

  @override
  String get duplicatesTitle => 'Duplicate scenes';

  @override
  String get duplicatesSubtitle =>
      'Copies of the same video, to merge or delete';

  @override
  String get duplicatesExact => 'Exact';

  @override
  String get duplicatesHigh => 'High';

  @override
  String get duplicatesMedium => 'Medium';

  @override
  String get duplicatesLow => 'Low';

  @override
  String get duplicatesSameLength => 'Same length';

  @override
  String get duplicatesNone => 'No duplicates found';

  @override
  String get duplicatesNoneHint =>
      'Stash compares the videos\' perceptual hashes (phashes). Generate them in the server tasks if they are missing, or lower the accuracy.';

  @override
  String duplicateGroupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups of look-alike scenes',
      one: '1 group of look-alike scenes',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesBest => 'Best quality';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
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
    return 'Update available: $version';
  }

  @override
  String get updateNone => 'Up to date';

  @override
  String get updateUnknown => 'Couldn\'t check for updates';

  @override
  String get databaseLabel => 'Database';

  @override
  String databaseSchema(int version) {
    return 'Schema version $version';
  }

  @override
  String get migrateTitle => 'Migrate the database?';

  @override
  String get migrateMessage =>
      'Stash was updated and its database needs migrating to the new version. Stash backs up the database first. This can take a while; keep Stash running meanwhile.';

  @override
  String migrateMessageSchemas(int from, int to) {
    return 'Stash was updated and its database needs migrating from schema $from to $to. Stash backs up the database first. This can take a while; keep Stash running meanwhile.';
  }

  @override
  String get migrateAction => 'Migrate';

  @override
  String get migrateRunning => 'Migrating the database…';

  @override
  String get migrateRunningHint =>
      'Keep Stash running. The app goes on once the server is ready.';

  @override
  String get migrateLeaveHint =>
      'This is taking a while. You can close this; the migration goes on on the server.';

  @override
  String get migrateLeft => 'The migration may still be running on the server.';

  @override
  String get migrateDone => 'Database migrated';

  @override
  String migrateFailed(String error) {
    return 'The migration failed: $error';
  }

  @override
  String get migrateBannerTitle => 'The database needs migrating';

  @override
  String get migrateBannerBody =>
      'Stash was updated. Until its database is migrated, the server shows nothing.';

  @override
  String get backupDatabase => 'Back up database';

  @override
  String get backupDatabaseSubtitle => 'A copy in Stash\'s backup folder';

  @override
  String get backupDatabaseConfirm =>
      'Stash saves a copy of its database in its backup folder (by default next to the database).';

  @override
  String get backupAction => 'Back up';

  @override
  String get backupDone => 'Database backed up';

  @override
  String get optimiseDatabase => 'Optimize database';

  @override
  String get optimiseDatabaseSubtitle =>
      'Compacts it and refreshes its statistics';

  @override
  String get optimiseDatabaseConfirm =>
      'Stash compacts the database and refreshes its statistics. On a large library this takes a few minutes, during which Stash may be slow.';

  @override
  String get serverLog => 'Server log';

  @override
  String get serverLogSubtitle => 'Stash\'s recent messages';

  @override
  String get serverLogEmpty => 'No messages at this level';

  @override
  String get logDebug => 'Debug';

  @override
  String get logInfo => 'Info';

  @override
  String get logWarning => 'Warning';

  @override
  String get logError => 'Error';

  @override
  String get refresh => 'Refresh';

  @override
  String get stopAllJobs => 'Stop all';

  @override
  String get whatsNew5Title => 'Manage your library';

  @override
  String get whatsNew5 =>
      'Hold a scene to select several, then tag, rate, set the studio or delete them at once.\nDelete scenes, images, galleries, performers, studios, tags and groups, their files too if you like.\nRate images, count O\'s and edit their details from the image viewer\'s ⋮.\nSave the current filter as a chip (in the web UI too); hold a chip to rename or delete it.\nDuplicate scenes: find copies of the same video, then keep the best or merge them.\nAfter a Stash update, migrate its database right from the app.';

  @override
  String get whatsNew5More =>
      'Use the frame on screen as the scene\'s cover (More in the player).\nGallery chapters, and any image as the gallery\'s cover.\nMerge performers or tags into one (edit → merge).\nServer tasks: Stash version and updates, the server log, database backup and optimization, stop all jobs.';

  @override
  String get filterPerformersAllOf => 'Performers (all of)';

  @override
  String get filterChoosePerformers => 'Choose performers';

  @override
  String get filterStudiosAnyOf => 'Studios (any of, with sub-studios)';

  @override
  String get filterAddStudio => 'Add studio';

  @override
  String get filterWatched => 'Watched';

  @override
  String get filterUnwatched => 'Unwatched';

  @override
  String get cleanupTitle => 'Clean-up stack';

  @override
  String get cleanupSubtitle => 'Go through scenes that aren\'t organized yet';

  @override
  String get cleanupSkip => 'Skip';

  @override
  String get cleanupOpenInPlayer => 'Open in player';

  @override
  String get cleanupKeep => 'Keep';

  @override
  String get cleanupRating => 'Rating';

  @override
  String get cleanupMarked => 'Marked for deletion';

  @override
  String cleanupPosition(int position, int total) {
    return '$position of $total';
  }

  @override
  String get cleanupEmpty => 'Nothing to clean up';

  @override
  String get cleanupEmptyHint => 'Every scene is marked organized.';

  @override
  String get cleanupDone => 'That was the whole stack';

  @override
  String get cleanupDoneHint =>
      'Skipped scenes are back the next time you open it.';

  @override
  String cleanupReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count marked scenes',
      one: 'Review 1 marked scene',
    );
    return '$_temp0';
  }

  @override
  String get cleanupReviewTitle => 'Marked for deletion';

  @override
  String get cleanupNothingMarked => 'Nothing marked for deletion';

  @override
  String get markerReel => 'Marker reel';

  @override
  String get playMarkerReel => 'Play marker reel';

  @override
  String reelPart(int index, int total) {
    return 'Reel $index/$total';
  }

  @override
  String get previousPart => 'Previous part';

  @override
  String get nextPart => 'Next part';

  @override
  String get leaveReel => 'Full video';

  @override
  String get skipMarked => 'Skip';

  @override
  String get skipSettingsTitle => 'Skip marked parts';

  @override
  String get skipNoTags => 'No tags chosen';

  @override
  String get skipTagsHint =>
      'While the video is inside a marker with one of these tags, the player shows a Skip button.';

  @override
  String get skipChooseTags => 'Choose tags';

  @override
  String get skipAutomatically => 'Skip automatically';

  @override
  String get skipAutomaticallySubtitle =>
      'Jumps over these parts without asking. Seek back into one to watch it.';

  @override
  String get sectionBackup => 'Backup';

  @override
  String get backupSummary => 'Export and import settings';

  @override
  String get backupExport => 'Export settings';

  @override
  String get backupExportSubtitle =>
      'Save them and your Watch later lists to a file';

  @override
  String get backupImport => 'Import settings';

  @override
  String get backupImportSubtitle => 'From a file you exported before';

  @override
  String get backupContents =>
      'The file holds your app settings, the Watch later lists and shorts settings, with the names and addresses of their servers.\nIt never holds API keys, passwords, logins or your PIN. The app lock, app icon and search history stay on this device.';

  @override
  String get backupImportTitle => 'Import settings?';

  @override
  String get backupApply => 'Import';

  @override
  String get backupImported => 'Settings imported';

  @override
  String get backupNothingToChange =>
      'Nothing to change: this device already has it all.';

  @override
  String get backupInvalid =>
      'This file isn’t a StashTube backup, or it is damaged.';

  @override
  String get backupNewer =>
      'This backup is from a newer version of StashTube. Update the app first.';

  @override
  String backupFailed(String error) {
    return 'That didn’t work: $error';
  }

  @override
  String backupSettingsChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings change',
      one: '1 setting changes',
    );
    return '$_temp0';
  }

  @override
  String backupWatchLaterAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos are added to Watch later',
      one: '1 video is added to Watch later',
    );
    return '$_temp0';
  }

  @override
  String get backupShortsSettings => 'Shorts settings are replaced';

  @override
  String get backupSkipped => 'Skipped';

  @override
  String backupUnknownServers(String servers) {
    return 'Not saved on this device: $servers. Add them with the same address, then import again.';
  }

  @override
  String get backupDefault => 'default';

  @override
  String get backupOn => 'on';

  @override
  String get backupOff => 'off';

  @override
  String get backupTheme => 'Theme';

  @override
  String get backupLibraryView => 'Library view';

  @override
  String get backupSubtitleLanguage => 'Subtitle language';

  @override
  String get backupShortsMode => 'Shorts or loops';

  @override
  String get qrShowTitle => 'Show QR code';

  @override
  String get qrShowSubtitle => 'Add this server on another device';

  @override
  String get qrScan => 'Scan QR code';

  @override
  String get qrScannerHint => 'Point the camera at a server’s QR code';

  @override
  String get qrScanHint =>
      'On the other device, open StashTube and tap “Scan QR code”.';

  @override
  String qrCodeFor(String name) {
    return 'QR code of $name';
  }

  @override
  String get qrKeyInclude => 'Include API key';

  @override
  String get qrKeyTitle => 'Include the API key?';

  @override
  String get qrKeyWarning =>
      'Anyone who scans or photographs this code gets full access to your server. Only show it to devices you trust.';

  @override
  String get qrKeyShown => 'This code contains your API key.';

  @override
  String get qrNoPassword =>
      'Username and password are never part of the code. Sign in on the other device.';

  @override
  String get qrFilled =>
      'Filled in from the QR code. Check the address, then connect.';

  @override
  String get qrFilledWithKey =>
      'Address and API key filled in from the QR code. Check the address, then connect.';

  @override
  String get qrUnknown => 'This QR code doesn’t describe a Stash server.';

  @override
  String get qrCameraDenied =>
      'StashTube may not use the camera. Allow it in the system settings.';

  @override
  String get qrCameraUnavailable => 'The camera can’t be opened.';

  @override
  String get whatsNew10Title => 'Clean up, skip and take along';

  @override
  String get whatsNew10 =>
      'Filter scenes by unwatched, performers and studios\nClean-up stack on the You page: rate, tag and organize scenes one by one, with a preview that jumps through each scene\nPlay only a video\'s marked parts, one after another: Marker reel above its markers.\nSkip intros and more: pick the tags in Settings → Playback.\nTap the library’s title to switch between scenes, images, performers, tags, your history and more.\nBack up your settings and Watch later lists to a file and import them on another device (Settings → Backup).';

  @override
  String get whatsNew10More =>
      'Add a server by scanning its QR code (Settings → Server → Show QR code).\nHold the app icon for a random video, shorts, watch later or search.\nChoose Longest or Shortest in the sort bar above the videos.\nThe library opens on the view you picked last.\nSave the order with a filter to use it again in StashTube or Stash.\nSettings → About now links to the privacy policy.';

  @override
  String get whatsNew11Title => 'More reliable, also when casting';

  @override
  String get whatsNew11 =>
      'More reliable: your place in a video, saved filters and groups are no longer lost, and slow servers get more time to answer.\nCasting: closing the player also ends the video on the TV, and a list goes on with the next video there.';

  @override
  String get whatsNew11More =>
      'Removing tags or performers from several scenes: nothing is ticked at first, you pick what goes.\nMany fixes: subtitles stay on when you change the quality, back ends a selection instead of leaving the app, long lists no longer skip entries, and more works with a screen reader.\nEasier on slow servers: the app asks them less often, and previews stop when nobody can see them.';
}
