import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'StashTube'**
  String get appTitle;

  /// No description provided for @scenesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scene} other{{count} scenes}}'**
  String scenesCount(int count);

  /// No description provided for @imagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String imagesCount(int count);

  /// No description provided for @playsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No plays} =1{1 play} other{{count} plays}}'**
  String playsCount(int count);

  /// No description provided for @savedServersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved server} other{{count} saved servers}}'**
  String savedServersCount(int count);

  /// No description provided for @subStudiosCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sub-studio} other{{count} sub-studios}}'**
  String subStudiosCount(int count);

  /// No description provided for @timeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'upcoming'**
  String get timeUpcoming;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String timeYearsAgo(int count);

  /// No description provided for @timeMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String timeMonthsAgo(int count);

  /// No description provided for @timeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week ago} other{{count} weeks ago}}'**
  String timeWeeksAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @librarySectionMenu.
  ///
  /// In en, this message translates to:
  /// **'Choose what the library shows'**
  String get librarySectionMenu;

  /// No description provided for @libraryMenuTipTitle.
  ///
  /// In en, this message translates to:
  /// **'More in your library'**
  String get libraryMenuTipTitle;

  /// No description provided for @libraryMenuTipBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the title to switch between scenes, images, galleries, markers, performers, studios, tags, groups and your own lists.'**
  String get libraryMenuTipBody;

  /// No description provided for @libraryScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get libraryScenes;

  /// No description provided for @libraryHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get libraryHistory;

  /// No description provided for @libraryWatchLater.
  ///
  /// In en, this message translates to:
  /// **'Watch later'**
  String get libraryWatchLater;

  /// No description provided for @libraryGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get libraryGroups;

  /// No description provided for @libraryImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get libraryImages;

  /// No description provided for @libraryGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get libraryGalleries;

  /// No description provided for @libraryStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get libraryStats;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing watched yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Scenes you play show up here.'**
  String get historyEmptyHint;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get tabPerformers;

  /// No description provided for @tabStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get tabStudios;

  /// No description provided for @tabSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get tabSubscriptions;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @tabWatchLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get tabWatchLater;

  /// No description provided for @tabTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tabTags;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @emptyDefault.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyDefault;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more – tap to retry'**
  String get loadMoreFailed;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String pageOf(int page, int count);

  /// No description provided for @pageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the page – try again'**
  String get pageLoadFailed;

  /// No description provided for @firstPage.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get firstPage;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @lastPage.
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get lastPage;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @pageRange.
  ///
  /// In en, this message translates to:
  /// **'1–{count}'**
  String pageRange(int count);

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @listPaging.
  ///
  /// In en, this message translates to:
  /// **'Long lists'**
  String get listPaging;

  /// No description provided for @pagingInfinite.
  ///
  /// In en, this message translates to:
  /// **'Infinite scrolling'**
  String get pagingInfinite;

  /// No description provided for @pagingPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pagingPages;

  /// No description provided for @channelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get channelUnknown;

  /// No description provided for @sceneMenuPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get sceneMenuPlay;

  /// No description provided for @sceneMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get sceneMoreOptions;

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String durationHours(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String durationMinutes(int count);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String durationSeconds(int count);

  /// No description provided for @starsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starsCount(int count);

  /// No description provided for @watchedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% watched'**
  String watchedPercent(int percent);

  /// No description provided for @markerAt.
  ///
  /// In en, this message translates to:
  /// **'Marker at {time}'**
  String markerAt(String time);

  /// No description provided for @markerFromTo.
  ///
  /// In en, this message translates to:
  /// **'Marker from {start} to {end}'**
  String markerFromTo(String start, String end);

  /// No description provided for @watchLaterRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from Watch later'**
  String get watchLaterRemove;

  /// No description provided for @watchLaterSave.
  ///
  /// In en, this message translates to:
  /// **'Save to Watch later'**
  String get watchLaterSave;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to {name}'**
  String goTo(String name);

  /// No description provided for @scenesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scenes found'**
  String get scenesEmpty;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your library is still empty'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Stash has to scan your media folders before scenes show up here. Start a scan in the server tasks.'**
  String get homeEmptyHint;

  /// No description provided for @openServerTasks.
  ///
  /// In en, this message translates to:
  /// **'Open server tasks'**
  String get openServerTasks;

  /// No description provided for @savedFilterConflict.
  ///
  /// In en, this message translates to:
  /// **'Not saved: \"{name}\" already has its own setting for {criteria}, and a saved filter can only hold one. Remove yours, or change the filter in Stash.'**
  String savedFilterConflict(String name, String criteria);

  /// No description provided for @savedFilterUnsupported.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\": ignored unsupported criteria ({criteria})'**
  String savedFilterUnsupported(String name, String criteria);

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterScenes.
  ///
  /// In en, this message translates to:
  /// **'Filter scenes'**
  String get filterScenes;

  /// No description provided for @filterImages.
  ///
  /// In en, this message translates to:
  /// **'Filter images'**
  String get filterImages;

  /// No description provided for @filterTagsAllOf.
  ///
  /// In en, this message translates to:
  /// **'Tags (all of)'**
  String get filterTagsAllOf;

  /// No description provided for @searchTags.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get searchTags;

  /// No description provided for @minimumRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minimumRating;

  /// No description provided for @ratingAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get ratingAny;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @playbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this video'**
  String get playbackFailed;

  /// No description provided for @otherQuality.
  ///
  /// In en, this message translates to:
  /// **'Other quality'**
  String get otherQuality;

  /// No description provided for @sortRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sortRecentlyAdded;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get sortShuffle;

  /// No description provided for @sortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTopRated;

  /// No description provided for @sortLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get sortLongest;

  /// No description provided for @sortShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get sortShortest;

  /// No description provided for @sortMostPlayed.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get sortMostPlayed;

  /// No description provided for @sortRecentlyWatched.
  ///
  /// In en, this message translates to:
  /// **'Recently watched'**
  String get sortRecentlyWatched;

  /// No description provided for @sortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get sortAlphabetical;

  /// No description provided for @sortGroupOrder.
  ///
  /// In en, this message translates to:
  /// **'Group order'**
  String get sortGroupOrder;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortMostScenes.
  ///
  /// In en, this message translates to:
  /// **'Most scenes'**
  String get sortMostScenes;

  /// No description provided for @sortFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get sortFavorites;

  /// No description provided for @sortFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get sortFileName;

  /// No description provided for @sortMostImages.
  ///
  /// In en, this message translates to:
  /// **'Most images'**
  String get sortMostImages;

  /// No description provided for @durationAny.
  ///
  /// In en, this message translates to:
  /// **'Any length'**
  String get durationAny;

  /// No description provided for @durationShort.
  ///
  /// In en, this message translates to:
  /// **'Under 10 min'**
  String get durationShort;

  /// No description provided for @durationMedium.
  ///
  /// In en, this message translates to:
  /// **'10–30 min'**
  String get durationMedium;

  /// No description provided for @durationLong.
  ///
  /// In en, this message translates to:
  /// **'Over 30 min'**
  String get durationLong;

  /// No description provided for @resolutionAny.
  ///
  /// In en, this message translates to:
  /// **'Any quality'**
  String get resolutionAny;

  /// No description provided for @galleriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gallery} other{{count} galleries}}'**
  String galleriesCount(int count);

  /// No description provided for @galleriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No galleries yet'**
  String get galleriesEmpty;

  /// No description provided for @galleriesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add image folders or zip files to your Stash library.'**
  String get galleriesEmptyHint;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @groupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get groupsEmpty;

  /// No description provided for @groupsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Groups need Stash v0.27 or newer.'**
  String get groupsEmptyHint;

  /// No description provided for @groupLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the group: {error}'**
  String groupLoadFailed(String error);

  /// No description provided for @groupNoScenes.
  ///
  /// In en, this message translates to:
  /// **'This group has no scenes'**
  String get groupNoScenes;

  /// No description provided for @addToGroup.
  ///
  /// In en, this message translates to:
  /// **'Add to group…'**
  String get addToGroup;

  /// No description provided for @addToGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to group'**
  String get addToGroupTitle;

  /// No description provided for @searchGroups.
  ///
  /// In en, this message translates to:
  /// **'Search groups'**
  String get searchGroups;

  /// No description provided for @groupsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No groups match'**
  String get groupsNoMatch;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get newGroup;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @addedToGroup.
  ///
  /// In en, this message translates to:
  /// **'Added to {group}'**
  String addedToGroup(String group);

  /// No description provided for @removedFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Removed from {group}'**
  String removedFromGroup(String group);

  /// No description provided for @groupUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the group: {error}'**
  String groupUpdateFailed(String error);

  /// No description provided for @groupCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the group: {error}'**
  String groupCreateFailed(String error);

  /// No description provided for @playAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get playAll;

  /// No description provided for @imagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No images yet'**
  String get imagesEmpty;

  /// No description provided for @statsLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get statsLibrary;

  /// No description provided for @statsScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get statsScenes;

  /// No description provided for @statsImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get statsImages;

  /// No description provided for @statsGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get statsGalleries;

  /// No description provided for @statsPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get statsPerformers;

  /// No description provided for @statsStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get statsStudios;

  /// No description provided for @statsTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get statsTags;

  /// No description provided for @statsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get statsStorage;

  /// No description provided for @statsTotalSize.
  ///
  /// In en, this message translates to:
  /// **'Total size'**
  String get statsTotalSize;

  /// No description provided for @statsAverageScene.
  ///
  /// In en, this message translates to:
  /// **'Average scene'**
  String get statsAverageScene;

  /// No description provided for @statsWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get statsWatching;

  /// No description provided for @statsPlays.
  ///
  /// In en, this message translates to:
  /// **'Plays'**
  String get statsPlays;

  /// No description provided for @statsWatchTime.
  ///
  /// In en, this message translates to:
  /// **'Watch time'**
  String get statsWatchTime;

  /// No description provided for @statsScenesWatched.
  ///
  /// In en, this message translates to:
  /// **'Scenes watched'**
  String get statsScenesWatched;

  /// No description provided for @statsOCount.
  ///
  /// In en, this message translates to:
  /// **'O-count'**
  String get statsOCount;

  /// No description provided for @statsWatchHistory.
  ///
  /// In en, this message translates to:
  /// **'Watch history'**
  String get statsWatchHistory;

  /// No description provided for @statsChartWeeks.
  ///
  /// In en, this message translates to:
  /// **'12 weeks'**
  String get statsChartWeeks;

  /// No description provided for @statsChartDays.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get statsChartDays;

  /// No description provided for @statsPlaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Plays per week'**
  String get statsPlaysPerWeek;

  /// No description provided for @statsPlaysPerDay.
  ///
  /// In en, this message translates to:
  /// **'Plays per day'**
  String get statsPlaysPerDay;

  /// No description provided for @statsChartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsChartTotal;

  /// No description provided for @statsChartAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsChartAverage;

  /// No description provided for @statsAveragePerWeek.
  ///
  /// In en, this message translates to:
  /// **'{average} per week'**
  String statsAveragePerWeek(String average);

  /// No description provided for @statsAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'{average} per day'**
  String statsAveragePerDay(String average);

  /// No description provided for @statsChartSummaryWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play this week, {average} on average} other{{count} plays this week, {average} on average}}'**
  String statsChartSummaryWeek(int count, String average);

  /// No description provided for @statsChartSummaryDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play today, {average} on average} other{{count} plays today, {average} on average}}'**
  String statsChartSummaryDay(int count, String average);

  /// No description provided for @statsChartWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String statsChartWeekOf(String date);

  /// No description provided for @statsChartBar.
  ///
  /// In en, this message translates to:
  /// **'{period}: {plays}'**
  String statsChartBar(String period, String plays);

  /// No description provided for @statsChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No plays in this period'**
  String get statsChartEmpty;

  /// No description provided for @statsChartPlaysNote.
  ///
  /// In en, this message translates to:
  /// **'Stash keeps the watch time per scene, not per play, so the chart counts plays.'**
  String get statsChartPlaysNote;

  /// No description provided for @statsChartTruncated.
  ///
  /// In en, this message translates to:
  /// **'Based on the {count} most recently played scenes.'**
  String statsChartTruncated(int count);

  /// No description provided for @watchLaterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get watchLaterEmpty;

  /// No description provided for @watchLaterEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Later\" on a scene to watch it afterwards.'**
  String get watchLaterEmptyHint;

  /// No description provided for @watchLaterDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device only, not on the server.'**
  String get watchLaterDeviceOnly;

  /// No description provided for @favoriteUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update favorite: {error}'**
  String favoriteUpdateFailed(String error);

  /// No description provided for @favorited.
  ///
  /// In en, this message translates to:
  /// **'Favorited'**
  String get favorited;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String ageYears(int age);

  /// No description provided for @performersTitle.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get performersTitle;

  /// No description provided for @performersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No performers found'**
  String get performersEmpty;

  /// No description provided for @partOf.
  ///
  /// In en, this message translates to:
  /// **'Part of {name}'**
  String partOf(String name);

  /// No description provided for @includeSubStudios.
  ///
  /// In en, this message translates to:
  /// **'Include sub-studios'**
  String get includeSubStudios;

  /// No description provided for @subStudios.
  ///
  /// In en, this message translates to:
  /// **'Sub-studios'**
  String get subStudios;

  /// No description provided for @studiosTitle.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get studiosTitle;

  /// No description provided for @studiosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No studios yet'**
  String get studiosEmpty;

  /// No description provided for @studiosEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Studios appear here once scenes in Stash have one.'**
  String get studiosEmptyHint;

  /// No description provided for @newPerformer.
  ///
  /// In en, this message translates to:
  /// **'New performer'**
  String get newPerformer;

  /// No description provided for @newStudio.
  ///
  /// In en, this message translates to:
  /// **'New studio'**
  String get newStudio;

  /// No description provided for @newTag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTag;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @tagCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create tag: {error}'**
  String tagCreateFailed(String error);

  /// No description provided for @tagsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save tags: {error}'**
  String tagsSaveFailed(String error);

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// No description provided for @tagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagsEmpty;

  /// No description provided for @tagAddOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Add or create a tag'**
  String get tagAddOrCreate;

  /// No description provided for @tagCreate.
  ///
  /// In en, this message translates to:
  /// **'Create #{name}'**
  String tagCreate(String name);

  /// No description provided for @tagsSave.
  ///
  /// In en, this message translates to:
  /// **'Save tags'**
  String get tagsSave;

  /// No description provided for @tagsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Create one with \"New tag\".'**
  String get tagsEmptyHint;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get continueWatching;

  /// No description provided for @newFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'New from favorites'**
  String get newFromFavorites;

  /// No description provided for @subscriptionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get subscriptionsEmpty;

  /// No description provided for @subscriptionsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Mark performers as favorites to see their newest scenes here.'**
  String get subscriptionsEmptyHint;

  /// No description provided for @performerHasNewScenes.
  ///
  /// In en, this message translates to:
  /// **'{name}, new scenes'**
  String performerHasNewScenes(String name);

  /// No description provided for @subscriptionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get subscriptionsAll;

  /// No description provided for @subscriptionsAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All favorites'**
  String get subscriptionsAllLabel;

  /// No description provided for @subscriptionsLatest.
  ///
  /// In en, this message translates to:
  /// **'Newest from your favorites'**
  String get subscriptionsLatest;

  /// No description provided for @scrollToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get scrollToTop;

  /// No description provided for @scrollToTopSetting.
  ///
  /// In en, this message translates to:
  /// **'\"Back to top\" button'**
  String get scrollToTopSetting;

  /// No description provided for @scrollToTopSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows a button to jump back to the top of long lists'**
  String get scrollToTopSettingSubtitle;

  /// No description provided for @subscriptionsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get subscriptionsShowAll;

  /// No description provided for @subscriptionsViewChannel.
  ///
  /// In en, this message translates to:
  /// **'View channel'**
  String get subscriptionsViewChannel;

  /// No description provided for @subscriptionsPerformerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos with {name} yet'**
  String subscriptionsPerformerEmpty(String name);

  /// No description provided for @subscriptionsSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to show only their videos, hold to open the channel'**
  String get subscriptionsSelectHint;

  /// No description provided for @newSinceLastVisit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new video since your last visit} other{{count} new videos since your last visit}}'**
  String newSinceLastVisit(int count);

  /// No description provided for @newSinceLastVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'New since your last visit'**
  String get newSinceLastVisitTitle;

  /// No description provided for @newSinceLastVisitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing new since your last visit'**
  String get newSinceLastVisitEmpty;

  /// No description provided for @randomScene.
  ///
  /// In en, this message translates to:
  /// **'Play a random scene'**
  String get randomScene;

  /// No description provided for @randomSceneNone.
  ///
  /// In en, this message translates to:
  /// **'There are no scenes to pick from'**
  String get randomSceneNone;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Stash'**
  String get searchHint;

  /// No description provided for @searchNoScenes.
  ///
  /// In en, this message translates to:
  /// **'No scenes match \"{term}\"'**
  String searchNoScenes(String term);

  /// No description provided for @searchNoScenesHint.
  ///
  /// In en, this message translates to:
  /// **'Try other words or check the spelling.'**
  String get searchNoScenesHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @popularTags.
  ///
  /// In en, this message translates to:
  /// **'Popular tags'**
  String get popularTags;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @searchIntro.
  ///
  /// In en, this message translates to:
  /// **'Search scenes, images, galleries, performers and studios'**
  String get searchIntro;

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServer;

  /// No description provided for @addServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a server'**
  String get addServerTitle;

  /// No description provided for @connectToStash.
  ///
  /// In en, this message translates to:
  /// **'Connect to Stash'**
  String get connectToStash;

  /// No description provided for @loginIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the address of your Stash server, e.g. 192.168.1.10. Without a port, Stash\'s default port 9999 is tried too.'**
  String get loginIntro;

  /// No description provided for @savedServers.
  ///
  /// In en, this message translates to:
  /// **'Saved servers'**
  String get savedServers;

  /// No description provided for @orAddAnotherServer.
  ///
  /// In en, this message translates to:
  /// **'Or add another server'**
  String get orAddAnotherServer;

  /// No description provided for @nameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameOptional;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home'**
  String get nameHint;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @serverUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http(s) URL'**
  String get serverUrlInvalid;

  /// No description provided for @apiKeyOptional.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get apiKeyOptional;

  /// No description provided for @signInWithPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Instead of an API key. Casting to a TV needs the API key.'**
  String get signInWithPasswordHint;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter username and password.'**
  String get loginIncomplete;

  /// No description provided for @apiKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the API key.'**
  String get apiKeyRequired;

  /// No description provided for @loginAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'This server needs a login'**
  String get loginAuthTitle;

  /// Under the login step's title: the server's name and host.
  ///
  /// In en, this message translates to:
  /// **'{name} · {host}'**
  String loginAuthServer(String name, String host);

  /// No description provided for @loginAuthIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an API key or with your Stash username and password.'**
  String get loginAuthIntro;

  /// No description provided for @loginMethodPassword.
  ///
  /// In en, this message translates to:
  /// **'Username & password'**
  String get loginMethodPassword;

  /// No description provided for @apiKeyWhere.
  ///
  /// In en, this message translates to:
  /// **'You find it in Stash under Settings → Security → API key.'**
  String get apiKeyWhere;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @changeServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Change address'**
  String get changeServerAddress;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @tryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try the demo'**
  String get tryDemo;

  /// No description provided for @tryDemoHint.
  ///
  /// In en, this message translates to:
  /// **'No Stash server at hand? Explore the app with sample videos from Big Buck Bunny, the open movie by the Blender Foundation (CC BY 3.0).'**
  String get tryDemoHint;

  /// No description provided for @demoServerName.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoServerName;

  /// No description provided for @removeServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"?'**
  String removeServerTitle(String name);

  /// No description provided for @removeServerBody.
  ///
  /// In en, this message translates to:
  /// **'Its URL and API key, watch later list and search history are removed from this device.'**
  String get removeServerBody;

  /// No description provided for @servers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get servers;

  /// No description provided for @serverOptions.
  ///
  /// In en, this message translates to:
  /// **'Server options'**
  String get serverOptions;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameServer.
  ///
  /// In en, this message translates to:
  /// **'Rename server'**
  String get renameServer;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @castDevice.
  ///
  /// In en, this message translates to:
  /// **'Cast device'**
  String get castDevice;

  /// No description provided for @cast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get cast;

  /// No description provided for @castingTo.
  ///
  /// In en, this message translates to:
  /// **'Casting to {device}'**
  String castingTo(String device);

  /// No description provided for @stopCasting.
  ///
  /// In en, this message translates to:
  /// **'Stop casting'**
  String get stopCasting;

  /// No description provided for @castTo.
  ///
  /// In en, this message translates to:
  /// **'Cast to'**
  String get castTo;

  /// No description provided for @castSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get castSearching;

  /// No description provided for @castSearchingHint.
  ///
  /// In en, this message translates to:
  /// **'Chromecast and the phone must be on the same Wi-Fi.'**
  String get castSearchingHint;

  /// No description provided for @castConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to {device}: {error}'**
  String castConnectFailed(String device, String error);

  /// No description provided for @castPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play on {device}: {error}'**
  String castPlayFailed(String device, String error);

  /// No description provided for @backToPreviousVideo.
  ///
  /// In en, this message translates to:
  /// **'Back to the previous video'**
  String get backToPreviousVideo;

  /// No description provided for @forwardToNextVideo.
  ///
  /// In en, this message translates to:
  /// **'Forward to the next video'**
  String get forwardToNextVideo;

  /// No description provided for @minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimize;

  /// No description provided for @back10.
  ///
  /// In en, this message translates to:
  /// **'Back 10 s'**
  String get back10;

  /// No description provided for @forward10.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 s'**
  String get forward10;

  /// No description provided for @seekForwardSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Forward 1 second} other{Forward {count} seconds}}'**
  String seekForwardSeconds(int count);

  /// No description provided for @seekBackSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Back 1 second} other{Back {count} seconds}}'**
  String seekBackSeconds(int count);

  /// No description provided for @seekBar.
  ///
  /// In en, this message translates to:
  /// **'Seek bar'**
  String get seekBar;

  /// No description provided for @seekBarValue.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String seekBarValue(String position, String duration);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @previousScene.
  ///
  /// In en, this message translates to:
  /// **'Previous scene'**
  String get previousScene;

  /// No description provided for @nextScene.
  ///
  /// In en, this message translates to:
  /// **'Next scene'**
  String get nextScene;

  /// No description provided for @navBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar'**
  String get navBarTitle;

  /// No description provided for @navBarIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {max} tabs and drag them into order. The first tab opens when the app starts.'**
  String navBarIntro(int max);

  /// No description provided for @navBarAlwaysShown.
  ///
  /// In en, this message translates to:
  /// **'Always shown'**
  String get navBarAlwaysShown;

  /// No description provided for @navBarAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least {count} tabs'**
  String navBarAtLeast(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get sectionServer;

  /// No description provided for @stashVersion.
  ///
  /// In en, this message translates to:
  /// **'Stash {version}'**
  String stashVersion(String version);

  /// No description provided for @unknownVersion.
  ///
  /// In en, this message translates to:
  /// **'unknown version'**
  String get unknownVersion;

  /// No description provided for @notReachable.
  ///
  /// In en, this message translates to:
  /// **'Not reachable'**
  String get notReachable;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @switchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get switchServer;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKey;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @isSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get isSet;

  /// No description provided for @serverAccess.
  ///
  /// In en, this message translates to:
  /// **'API key or login'**
  String get serverAccess;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @accentColorLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} accent color'**
  String accentColorLabel(String name);

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorIndigo;

  /// No description provided for @colorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get colorAmber;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @sectionPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get sectionPlayback;

  /// No description provided for @preferredQuality.
  ///
  /// In en, this message translates to:
  /// **'Preferred quality'**
  String get preferredQuality;

  /// No description provided for @qualityOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get qualityOriginal;

  /// No description provided for @preferredQualityHint.
  ///
  /// In en, this message translates to:
  /// **'Used when a scene offers it, otherwise the next lower one. Smaller videos play their original file. Also changes with HD in the player.'**
  String get preferredQualityHint;

  /// No description provided for @qualitySummary.
  ///
  /// In en, this message translates to:
  /// **'Quality: {quality}'**
  String qualitySummary(String quality);

  /// No description provided for @sectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get sectionPrivacy;

  /// No description provided for @removeThisServer.
  ///
  /// In en, this message translates to:
  /// **'Remove this server'**
  String get removeThisServer;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After 1 minute} other{After {count} minutes}}'**
  String lockAfterMinutes(int count);

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN when opening the app'**
  String get appLockSubtitle;

  /// No description provided for @appLockOnSummary.
  ///
  /// In en, this message translates to:
  /// **'App lock on'**
  String get appLockOnSummary;

  /// No description provided for @appLockOffSummary.
  ///
  /// In en, this message translates to:
  /// **'App lock off'**
  String get appLockOffSummary;

  /// No description provided for @unlockBiometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID / fingerprint'**
  String get unlockBiometric;

  /// No description provided for @lockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockNow;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @hideInSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Hide in app switcher'**
  String get hideInSwitcher;

  /// No description provided for @hideInSwitcherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Covers the app in the recent apps view. On Android this also blocks screenshots.'**
  String get hideInSwitcherSubtitle;

  /// No description provided for @appIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon;

  /// No description provided for @appIconHint.
  ///
  /// In en, this message translates to:
  /// **'On Android the name on the home screen changes too and the launcher may need a moment. On iOS only the icon changes and the system shows a confirmation.'**
  String get appIconHint;

  /// No description provided for @appIconFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the icon: {error}'**
  String appIconFailed(String error);

  /// No description provided for @appIconStash.
  ///
  /// In en, this message translates to:
  /// **'StashTube'**
  String get appIconStash;

  /// No description provided for @appIconNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get appIconNotes;

  /// No description provided for @appIconCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get appIconCalculator;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock StashTube'**
  String get unlockReason;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @choosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get choosePin;

  /// No description provided for @repeatPin.
  ///
  /// In en, this message translates to:
  /// **'Repeat the PIN'**
  String get repeatPin;

  /// No description provided for @enterYourPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterYourPin;

  /// No description provided for @streamOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original file'**
  String get streamOriginal;

  /// No description provided for @streamAdaptive.
  ///
  /// In en, this message translates to:
  /// **'Adaptive streaming'**
  String get streamAdaptive;

  /// No description provided for @streamTranscoded.
  ///
  /// In en, this message translates to:
  /// **'Transcoded – seeking may be limited'**
  String get streamTranscoded;

  /// No description provided for @noAlternativeStreams.
  ///
  /// In en, this message translates to:
  /// **'No alternative streams available'**
  String get noAlternativeStreams;

  /// No description provided for @streamsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load streams'**
  String get streamsLoadFailed;

  /// No description provided for @chapters.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get chapters;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @upNextEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing else to watch here'**
  String get upNextEmpty;

  /// No description provided for @moreFrom.
  ///
  /// In en, this message translates to:
  /// **'More from {name}'**
  String moreFrom(String name);

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @queuePosition.
  ///
  /// In en, this message translates to:
  /// **'{position} / {count}'**
  String queuePosition(int position, int count);

  /// No description provided for @queuePositionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Scene {position} of {count}'**
  String queuePositionSemantics(int position, int count);

  /// No description provided for @addTags.
  ///
  /// In en, this message translates to:
  /// **'Add tags'**
  String get addTags;

  /// No description provided for @editTags.
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get editTags;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'...more'**
  String get showMore;

  /// No description provided for @moreTags.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String moreTags(int count);

  /// No description provided for @moreTagsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more tag} other{{count} more tags}}'**
  String moreTagsSemantics(int count);

  /// No description provided for @showDescription.
  ///
  /// In en, this message translates to:
  /// **'Show description'**
  String get showDescription;

  /// No description provided for @sceneDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sceneDescription;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {error}'**
  String saveFailed(String error);

  /// No description provided for @removeRating.
  ///
  /// In en, this message translates to:
  /// **'Remove rating'**
  String get removeRating;

  /// No description provided for @rateScene.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateScene;

  /// No description provided for @rateThisPerformer.
  ///
  /// In en, this message translates to:
  /// **'Rate this performer'**
  String get rateThisPerformer;

  /// No description provided for @rateThisStudio.
  ///
  /// In en, this message translates to:
  /// **'Rate this studio'**
  String get rateThisStudio;

  /// No description provided for @rateThisScene.
  ///
  /// In en, this message translates to:
  /// **'Rate this scene'**
  String get rateThisScene;

  /// No description provided for @ratingButtonSemantics.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating}'**
  String ratingButtonSemantics(String rating);

  /// No description provided for @rateStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rate 1 star} other{Rate {count} stars}}'**
  String rateStars(int count);

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingLabel;

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No rating} =1{1 of 5 stars} other{{count} of 5 stars}}'**
  String ratingValue(int count);

  /// No description provided for @addO.
  ///
  /// In en, this message translates to:
  /// **'Add O'**
  String get addO;

  /// No description provided for @oCountValue.
  ///
  /// In en, this message translates to:
  /// **'O-count: {count}'**
  String oCountValue(int count);

  /// No description provided for @oCounterLabel.
  ///
  /// In en, this message translates to:
  /// **'O · {count}'**
  String oCounterLabel(int count);

  /// No description provided for @oCounterSemantics.
  ///
  /// In en, this message translates to:
  /// **'O-counter: {count}'**
  String oCounterSemantics(int count);

  /// No description provided for @oCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'O-counter'**
  String get oCounterTitle;

  /// No description provided for @removeO.
  ///
  /// In en, this message translates to:
  /// **'Remove one O'**
  String get removeO;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @editSceneDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit scene details'**
  String get editSceneDetails;

  /// No description provided for @marker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get marker;

  /// No description provided for @addMarkerHere.
  ///
  /// In en, this message translates to:
  /// **'Add a marker at the current position'**
  String get addMarkerHere;

  /// No description provided for @markerAdded.
  ///
  /// In en, this message translates to:
  /// **'Marker added at {time}'**
  String markerAdded(String time);

  /// No description provided for @markerAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add marker: {error}'**
  String markerAddFailed(String error);

  /// No description provided for @addMarkerAt.
  ///
  /// In en, this message translates to:
  /// **'Add marker at {time}'**
  String addMarkerAt(String time);

  /// No description provided for @titleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get titleOptional;

  /// No description provided for @primaryTagRequired.
  ///
  /// In en, this message translates to:
  /// **'Primary tag (required)'**
  String get primaryTagRequired;

  /// No description provided for @addMarker.
  ///
  /// In en, this message translates to:
  /// **'Add marker'**
  String get addMarker;

  /// No description provided for @markerRange.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end}'**
  String markerRange(String start, String end);

  /// No description provided for @markerRangeWithLength.
  ///
  /// In en, this message translates to:
  /// **'{range} · {length}'**
  String markerRangeWithLength(String range, String length);

  /// No description provided for @markerEndOptional.
  ///
  /// In en, this message translates to:
  /// **'End (optional)'**
  String get markerEndOptional;

  /// No description provided for @markerEndSet.
  ///
  /// In en, this message translates to:
  /// **'Set end to current position'**
  String get markerEndSet;

  /// No description provided for @markerEndEarlier.
  ///
  /// In en, this message translates to:
  /// **'End 5 seconds earlier'**
  String get markerEndEarlier;

  /// No description provided for @markerEndLater.
  ///
  /// In en, this message translates to:
  /// **'End 5 seconds later'**
  String get markerEndLater;

  /// No description provided for @markerEndClear.
  ///
  /// In en, this message translates to:
  /// **'Remove end'**
  String get markerEndClear;

  /// No description provided for @markerEndInvalid.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get markerEndInvalid;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @exitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get exitFullscreen;

  /// No description provided for @fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get fullscreen;

  /// No description provided for @subtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get subtitles;

  /// No description provided for @subtitlesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get subtitlesOff;

  /// No description provided for @captionUnknownLanguage.
  ///
  /// In en, this message translates to:
  /// **'Unknown language'**
  String get captionUnknownLanguage;

  /// No description provided for @clearField.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearField;

  /// No description provided for @searchStudios.
  ///
  /// In en, this message translates to:
  /// **'Search studios'**
  String get searchStudios;

  /// No description provided for @searchPerformers.
  ///
  /// In en, this message translates to:
  /// **'Search performers'**
  String get searchPerformers;

  /// No description provided for @searchImages.
  ///
  /// In en, this message translates to:
  /// **'Search images'**
  String get searchImages;

  /// No description provided for @imagesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No images match the search or filters.'**
  String get imagesNoMatch;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editScene.
  ///
  /// In en, this message translates to:
  /// **'Edit scene'**
  String get editScene;

  /// No description provided for @fieldCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get fieldCover;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get fieldDetails;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get fieldStudio;

  /// No description provided for @fieldPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get fieldPerformers;

  /// No description provided for @organized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get organized;

  /// No description provided for @organizedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Metadata is complete'**
  String get organizedSubtitle;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderTransFemale.
  ///
  /// In en, this message translates to:
  /// **'Trans female'**
  String get genderTransFemale;

  /// No description provided for @genderTransMale.
  ///
  /// In en, this message translates to:
  /// **'Trans male'**
  String get genderTransMale;

  /// No description provided for @genderIntersex.
  ///
  /// In en, this message translates to:
  /// **'Intersex'**
  String get genderIntersex;

  /// No description provided for @genderNonBinary.
  ///
  /// In en, this message translates to:
  /// **'Non-binary'**
  String get genderNonBinary;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'A name is required'**
  String get nameRequired;

  /// No description provided for @editPerformer.
  ///
  /// In en, this message translates to:
  /// **'Edit performer'**
  String get editPerformer;

  /// No description provided for @fieldImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get fieldImage;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldDisambiguation.
  ///
  /// In en, this message translates to:
  /// **'Disambiguation'**
  String get fieldDisambiguation;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get fieldBirthdate;

  /// No description provided for @fieldCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get fieldCountryCode;

  /// No description provided for @countryCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. DE'**
  String get countryCodeHint;

  /// No description provided for @editStudio.
  ///
  /// In en, this message translates to:
  /// **'Edit studio'**
  String get editStudio;

  /// No description provided for @fieldLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get fieldLogo;

  /// No description provided for @fieldParentStudio.
  ///
  /// In en, this message translates to:
  /// **'Parent studio'**
  String get fieldParentStudio;

  /// No description provided for @studioOwnParent.
  ///
  /// In en, this message translates to:
  /// **'A studio can\'t be its own parent'**
  String get studioOwnParent;

  /// No description provided for @fieldWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get fieldWebsite;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @editGallery.
  ///
  /// In en, this message translates to:
  /// **'Edit gallery'**
  String get editGallery;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid URL'**
  String get invalidUrl;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhoto;

  /// No description provided for @fromUrl.
  ///
  /// In en, this message translates to:
  /// **'From URL'**
  String get fromUrl;

  /// No description provided for @keepCurrentImage.
  ///
  /// In en, this message translates to:
  /// **'Keep current image'**
  String get keepCurrentImage;

  /// No description provided for @imageFromUrl.
  ///
  /// In en, this message translates to:
  /// **'Image from URL'**
  String get imageFromUrl;

  /// No description provided for @use.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get use;

  /// No description provided for @enterFullUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a full URL, e.g. https://…'**
  String get enterFullUrl;

  /// No description provided for @urls.
  ///
  /// In en, this message translates to:
  /// **'URLs'**
  String get urls;

  /// No description provided for @removeUrl.
  ///
  /// In en, this message translates to:
  /// **'Remove URL'**
  String get removeUrl;

  /// No description provided for @addUrl.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get addUrl;

  /// No description provided for @errorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server: {detail}'**
  String errorUnreachable(String detail);

  /// Banner at the top of the app while the server can't be reached.
  ///
  /// In en, this message translates to:
  /// **'Server not reachable'**
  String get connectionLostTitle;

  /// No description provided for @connectionLostBody.
  ///
  /// In en, this message translates to:
  /// **'{server} doesn\'t answer. Are you outside your home network?'**
  String connectionLostBody(String server);

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Not authorized – check the API key or login.'**
  String get errorUnauthorized;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorNotReady.
  ///
  /// In en, this message translates to:
  /// **'Server is reachable but not ready (status: {status}).'**
  String errorNotReady(String status);

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved.'**
  String get errorNotSaved;

  /// iOS blocked the connection to a server in the home network because the Local Network permission is off.
  ///
  /// In en, this message translates to:
  /// **'StashTube can\'t reach your local network. Allow it in Settings → Privacy & Security → Local Network → StashTube.'**
  String get errorLocalNetworkDenied;

  /// No description provided for @errorLocalNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'No access to the local network'**
  String get errorLocalNetworkTitle;

  /// No description provided for @errorUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get errorUnreachableTitle;

  /// No description provided for @errorUnreachableHint.
  ///
  /// In en, this message translates to:
  /// **'Check that the server is running and that you\'re in its network or connected to your VPN.'**
  String get errorUnreachableHint;

  /// No description provided for @errorUnauthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get errorUnauthorizedTitle;

  /// No description provided for @errorUnauthorizedHint.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t accept the API key or login. Check them in the server settings.'**
  String get errorUnauthorizedHint;

  /// No description provided for @errorInvalidCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed'**
  String get errorInvalidCredentialsTitle;

  /// No description provided for @errorNotReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Server not ready'**
  String get errorNotReadyTitle;

  /// No description provided for @errorNotReadyHint.
  ///
  /// In en, this message translates to:
  /// **'The server is running but not set up yet. Finish its setup in Stash\'s web interface.'**
  String get errorNotReadyHint;

  /// No description provided for @errorNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errorNotFoundTitle;

  /// No description provided for @errorNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted or moved on the server.'**
  String get errorNotFoundHint;

  /// No description provided for @errorServerHint.
  ///
  /// In en, this message translates to:
  /// **'The server reported an error. The details may help.'**
  String get errorServerHint;

  /// No description provided for @errorUnexpectedHint.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Try again, or look at the details.'**
  String get errorUnexpectedHint;

  /// Button under an error that shows its technical message.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get errorShowDetails;

  /// No description provided for @errorHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get errorHideDetails;

  /// No description provided for @navBarCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} tabs chosen'**
  String navBarCount(int count, int max);

  /// No description provided for @fileInfo.
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get fileInfo;

  /// No description provided for @fileInfoFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{File info} other{File info ({count} files)}}'**
  String fileInfoFiles(int count);

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileName;

  /// No description provided for @filePath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get filePath;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fileSize;

  /// No description provided for @fileFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get fileFormat;

  /// No description provided for @fileResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get fileResolution;

  /// No description provided for @fileDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get fileDuration;

  /// No description provided for @fileVideoCodec.
  ///
  /// In en, this message translates to:
  /// **'Video codec'**
  String get fileVideoCodec;

  /// No description provided for @fileAudioCodec.
  ///
  /// In en, this message translates to:
  /// **'Audio codec'**
  String get fileAudioCodec;

  /// No description provided for @fileFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get fileFrameRate;

  /// No description provided for @fileBitRate.
  ///
  /// In en, this message translates to:
  /// **'Bit rate'**
  String get fileBitRate;

  /// No description provided for @fileModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get fileModified;

  /// No description provided for @imageVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Video: {title}, {duration}'**
  String imageVideoLabel(String title, String duration);

  /// No description provided for @imageVideoMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get imageVideoMute;

  /// No description provided for @imageVideoUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get imageVideoUnmute;

  /// No description provided for @imageVideoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get imageVideoPlay;

  /// No description provided for @imageVideoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get imageVideoPause;

  /// No description provided for @imagesPlayAsShorts.
  ///
  /// In en, this message translates to:
  /// **'Play as shorts'**
  String get imagesPlayAsShorts;

  /// No description provided for @imagesClips.
  ///
  /// In en, this message translates to:
  /// **'Clips'**
  String get imagesClips;

  /// Tooltip of the image viewer's info button and title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Image info'**
  String get imageInfo;

  /// No description provided for @imagePhotographer.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get imagePhotographer;

  /// No description provided for @imageDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get imageDimensions;

  /// No description provided for @imageOCounter.
  ///
  /// In en, this message translates to:
  /// **'O-counter'**
  String get imageOCounter;

  /// No description provided for @imageTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get imageTags;

  /// No description provided for @imageGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get imageGalleries;

  /// When the image was added to Stash.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get imageCreated;

  /// No description provided for @imageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get imageUpdated;

  /// No description provided for @copyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// No description provided for @pathCopied.
  ///
  /// In en, this message translates to:
  /// **'Path copied'**
  String get pathCopied;

  /// No description provided for @framesPerSecond.
  ///
  /// In en, this message translates to:
  /// **'{fps} fps'**
  String framesPerSecond(String fps);

  /// No description provided for @megabitsPerSecond.
  ///
  /// In en, this message translates to:
  /// **'{rate} Mbit/s'**
  String megabitsPerSecond(String rate);

  /// No description provided for @tabShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get tabShorts;

  /// No description provided for @shortsSettings.
  ///
  /// In en, this message translates to:
  /// **'Shorts settings'**
  String get shortsSettings;

  /// No description provided for @shortsTags.
  ///
  /// In en, this message translates to:
  /// **'Preferred tags'**
  String get shortsTags;

  /// No description provided for @shortsTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Videos with one of these tags show up more often.'**
  String get shortsTagsHint;

  /// No description provided for @shortsOnlyTags.
  ///
  /// In en, this message translates to:
  /// **'Only these tags'**
  String get shortsOnlyTags;

  /// No description provided for @shortsOnlyTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Leave out videos without any of the tags'**
  String get shortsOnlyTagsHint;

  /// No description provided for @shortsModeShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get shortsModeShorts;

  /// No description provided for @shortsModeLoops.
  ///
  /// In en, this message translates to:
  /// **'Loops'**
  String get shortsModeLoops;

  /// No description provided for @shortsModeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Shorts or loops'**
  String get shortsModeSemantics;

  /// No description provided for @shortsLoopsHint.
  ///
  /// In en, this message translates to:
  /// **'Loops play scene markers, each one repeating on its own; the tags and \"portrait only\" apply to them, the length doesn\'t.'**
  String get shortsLoopsHint;

  /// No description provided for @shortsMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Maximum length'**
  String get shortsMaxLength;

  /// No description provided for @shortsLengthOneMinute.
  ///
  /// In en, this message translates to:
  /// **'Up to 1 min'**
  String get shortsLengthOneMinute;

  /// No description provided for @shortsLengthThreeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 min'**
  String get shortsLengthThreeMinutes;

  /// No description provided for @shortsLengthTenMinutes.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 min'**
  String get shortsLengthTenMinutes;

  /// No description provided for @shortsMaxLengthHint.
  ///
  /// In en, this message translates to:
  /// **'Only for videos: a marker plays its marked part.'**
  String get shortsMaxLengthHint;

  /// No description provided for @shortsPortraitOnly.
  ///
  /// In en, this message translates to:
  /// **'Portrait videos only'**
  String get shortsPortraitOnly;

  /// No description provided for @shortMarkerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Marker: {title}'**
  String shortMarkerSemantics(String title);

  /// No description provided for @shortsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shorts found'**
  String get shortsEmpty;

  /// No description provided for @shortsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Shorts are short portrait videos. Try a longer maximum length or other tags.'**
  String get shortsEmptyHint;

  /// No description provided for @shortsFullVideo.
  ///
  /// In en, this message translates to:
  /// **'Full video'**
  String get shortsFullVideo;

  /// No description provided for @sectionSceneCards.
  ///
  /// In en, this message translates to:
  /// **'Video cards'**
  String get sectionSceneCards;

  /// No description provided for @sectionPreviewsCards.
  ///
  /// In en, this message translates to:
  /// **'Previews & cards'**
  String get sectionPreviewsCards;

  /// No description provided for @cardChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel on cards'**
  String get cardChannel;

  /// No description provided for @cardChannelStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get cardChannelStudio;

  /// No description provided for @cardChannelPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get cardChannelPerformers;

  /// No description provided for @thumbnailFit.
  ///
  /// In en, this message translates to:
  /// **'Thumbnails'**
  String get thumbnailFit;

  /// No description provided for @thumbnailFitWhole.
  ///
  /// In en, this message translates to:
  /// **'Show whole'**
  String get thumbnailFitWhole;

  /// No description provided for @thumbnailFitFill.
  ///
  /// In en, this message translates to:
  /// **'Fill (crop)'**
  String get thumbnailFitFill;

  /// No description provided for @cardShowPlays.
  ///
  /// In en, this message translates to:
  /// **'Show plays'**
  String get cardShowPlays;

  /// No description provided for @cardShowRating.
  ///
  /// In en, this message translates to:
  /// **'Show rating'**
  String get cardShowRating;

  /// No description provided for @shortsRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get shortsRate;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @fastForward2x.
  ///
  /// In en, this message translates to:
  /// **'2× speed'**
  String get fastForward2x;

  /// No description provided for @gestureTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Player gestures'**
  String get gestureTipsTitle;

  /// No description provided for @gestureTipDoubleTap.
  ///
  /// In en, this message translates to:
  /// **'Double-tap left or right: {seconds} s back/forward, keep tapping to skip further'**
  String gestureTipDoubleTap(int seconds);

  /// No description provided for @gestureTipHold.
  ///
  /// In en, this message translates to:
  /// **'Hold: 2× speed'**
  String get gestureTipHold;

  /// No description provided for @gestureTipPinch.
  ///
  /// In en, this message translates to:
  /// **'Pinch: zoom'**
  String get gestureTipPinch;

  /// No description provided for @gestureTipSwipeDown.
  ///
  /// In en, this message translates to:
  /// **'Swipe down: minimize'**
  String get gestureTipSwipeDown;

  /// No description provided for @gestureTipsDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gestureTipsDone;

  /// No description provided for @showGestureTipsAgain.
  ///
  /// In en, this message translates to:
  /// **'Show gesture tips again'**
  String get showGestureTipsAgain;

  /// No description provided for @showGestureTipsAgainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The next time the player\'s controls appear'**
  String get showGestureTipsAgainSubtitle;

  /// No description provided for @sectionDoubleTapSeek.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to seek'**
  String get sectionDoubleTapSeek;

  /// No description provided for @doubleTapSeek.
  ///
  /// In en, this message translates to:
  /// **'Double-tap seeking'**
  String get doubleTapSeek;

  /// No description provided for @doubleTapSeekSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Double-tap the left or right side of the video. Off: a tap shows the controls right away.'**
  String get doubleTapSeekSubtitle;

  /// No description provided for @seekStep.
  ///
  /// In en, this message translates to:
  /// **'Skip by'**
  String get seekStep;

  /// No description provided for @seekCumulative.
  ///
  /// In en, this message translates to:
  /// **'Keep tapping to skip further'**
  String get seekCumulative;

  /// No description provided for @seekSequenceExample.
  ///
  /// In en, this message translates to:
  /// **'In total: {totals} s …'**
  String seekSequenceExample(String totals);

  /// No description provided for @lockTouch.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get lockTouch;

  /// No description provided for @touchLocked.
  ///
  /// In en, this message translates to:
  /// **'Screen locked'**
  String get touchLocked;

  /// No description provided for @holdToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Hold to unlock'**
  String get holdToUnlock;

  /// No description provided for @unlockTouch.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockTouch;

  /// No description provided for @unknownStudio.
  ///
  /// In en, this message translates to:
  /// **'Unknown studio'**
  String get unknownStudio;

  /// No description provided for @unknownPerformer.
  ///
  /// In en, this message translates to:
  /// **'Unknown performer'**
  String get unknownPerformer;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @speedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get speedNormal;

  /// No description provided for @zoomOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get zoomOriginal;

  /// No description provided for @zoomFill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get zoomFill;

  /// No description provided for @speedValue.
  ///
  /// In en, this message translates to:
  /// **'{rate}×'**
  String speedValue(double rate);

  /// No description provided for @editServer.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get editServer;

  /// No description provided for @statsAndServer.
  ///
  /// In en, this message translates to:
  /// **'Stats & server'**
  String get statsAndServer;

  /// No description provided for @airPlay.
  ///
  /// In en, this message translates to:
  /// **'AirPlay'**
  String get airPlay;

  /// No description provided for @airPlayHint.
  ///
  /// In en, this message translates to:
  /// **'Apple TV and AirPlay TVs'**
  String get airPlayHint;

  /// No description provided for @moreViews.
  ///
  /// In en, this message translates to:
  /// **'More views'**
  String get moreViews;

  /// No description provided for @tabYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tabYou;

  /// No description provided for @colorStashTube.
  ///
  /// In en, this message translates to:
  /// **'StashTube'**
  String get colorStashTube;

  /// No description provided for @searchScenes.
  ///
  /// In en, this message translates to:
  /// **'Search scenes'**
  String get searchScenes;

  /// No description provided for @searchGalleries.
  ///
  /// In en, this message translates to:
  /// **'Search galleries'**
  String get searchGalleries;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{term}\"'**
  String searchNoResults(String term);

  /// Screen reader label of a search completion row.
  ///
  /// In en, this message translates to:
  /// **'Search for {text}'**
  String searchFor(String text);

  /// Tooltip of the arrow that puts a completion into the search field without searching.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get searchFillIn;

  /// No description provided for @searchFillInText.
  ///
  /// In en, this message translates to:
  /// **'Fill in {text}'**
  String searchFillInText(String text);

  /// No description provided for @searchRemoveFromHistory.
  ///
  /// In en, this message translates to:
  /// **'Remove {text} from recent searches'**
  String searchRemoveFromHistory(String text);

  /// Header above performers, tags and studios matching the typed text, which open their pages.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get searchGoTo;

  /// No description provided for @searchOtherAreas.
  ///
  /// In en, this message translates to:
  /// **'Search other areas'**
  String get searchOtherAreas;

  /// No description provided for @searchClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get searchClearFilters;

  /// No description provided for @searchFiltersActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Active filters may hide results.'**
  String get searchFiltersActiveHint;

  /// No description provided for @pictureInPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture'**
  String get pictureInPicture;

  /// No description provided for @pipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture isn\'t available for this video.'**
  String get pipUnavailable;

  /// No description provided for @autoPip.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture when leaving the app'**
  String get autoPip;

  /// No description provided for @autoPipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A playing video continues in a small window.'**
  String get autoPipSubtitle;

  /// No description provided for @backgroundPlayback.
  ///
  /// In en, this message translates to:
  /// **'Background playback'**
  String get backgroundPlayback;

  /// No description provided for @backgroundPlaybackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The sound keeps playing while the app is in the background.'**
  String get backgroundPlaybackSubtitle;

  /// No description provided for @nextVideoIn.
  ///
  /// In en, this message translates to:
  /// **'Next video in {seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String nextVideoIn(int seconds);

  /// No description provided for @playNow.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get playNow;

  /// No description provided for @saveStill.
  ///
  /// In en, this message translates to:
  /// **'Save current frame'**
  String get saveStill;

  /// No description provided for @stillSaved.
  ///
  /// In en, this message translates to:
  /// **'Frame saved to your photos.'**
  String get stillSaved;

  /// No description provided for @stillNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The frame could not be saved.'**
  String get stillNotSaved;

  /// No description provided for @bufferFully.
  ///
  /// In en, this message translates to:
  /// **'Buffer fully before playing'**
  String get bufferFully;

  /// No description provided for @bufferFullySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Playback starts once the whole video is loaded. Needs memory and time on long videos; the play button starts it sooner.'**
  String get bufferFullySubtitle;

  /// No description provided for @performerShorts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 short} other{{count} shorts}}'**
  String performerShorts(int count);

  /// No description provided for @channelTabVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get channelTabVideos;

  /// No description provided for @channelTabShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get channelTabShorts;

  /// No description provided for @channelTabMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get channelTabMarkers;

  /// No description provided for @channelTabImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get channelTabImages;

  /// No description provided for @channelTabGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get channelTabGalleries;

  /// Tab of a performer's or studio's page with their details and links.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get channelTabAbout;

  /// No description provided for @channelAboutEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get channelAboutEmpty;

  /// No description provided for @channelLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get channelLinks;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openLink;

  /// No description provided for @openLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {url}'**
  String openLinkFailed(String url);

  /// Opens the scene in the Stash web interface in the browser.
  ///
  /// In en, this message translates to:
  /// **'Open in Stash'**
  String get openInStash;

  /// No description provided for @fieldAliases.
  ///
  /// In en, this message translates to:
  /// **'Also known as'**
  String get fieldAliases;

  /// No description provided for @fieldDeathDate.
  ///
  /// In en, this message translates to:
  /// **'Died'**
  String get fieldDeathDate;

  /// No description provided for @fieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// No description provided for @fieldEthnicity.
  ///
  /// In en, this message translates to:
  /// **'Ethnicity'**
  String get fieldEthnicity;

  /// No description provided for @fieldHairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair color'**
  String get fieldHairColor;

  /// No description provided for @fieldEyeColor.
  ///
  /// In en, this message translates to:
  /// **'Eye color'**
  String get fieldEyeColor;

  /// No description provided for @fieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get fieldHeight;

  /// No description provided for @fieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get fieldWeight;

  /// No description provided for @fieldMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get fieldMeasurements;

  /// No description provided for @fieldCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get fieldCareer;

  /// No description provided for @fieldTattoos.
  ///
  /// In en, this message translates to:
  /// **'Tattoos'**
  String get fieldTattoos;

  /// No description provided for @fieldPiercings.
  ///
  /// In en, this message translates to:
  /// **'Piercings'**
  String get fieldPiercings;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'{cm} cm'**
  String heightCm(int cm);

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String weightKg(int kg);

  /// No description provided for @themeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your look'**
  String get themeWelcomeTitle;

  /// No description provided for @themeWelcomeText.
  ///
  /// In en, this message translates to:
  /// **'Light or dark, and an accent color. You can change this anytime in the settings.'**
  String get themeWelcomeText;

  /// No description provided for @lockScreenControls.
  ///
  /// In en, this message translates to:
  /// **'Show on the lock screen'**
  String get lockScreenControls;

  /// No description provided for @lockScreenControlsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Title, picture and controls on the lock screen and in the notification. Leave off for discretion.'**
  String get lockScreenControlsSubtitle;

  /// No description provided for @libraryMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get libraryMarkers;

  /// No description provided for @markersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No markers yet'**
  String get markersEmpty;

  /// No description provided for @markersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Mark a moment in the player with \"Marker\".'**
  String get markersEmptyHint;

  /// No description provided for @markersPlayAsShorts.
  ///
  /// In en, this message translates to:
  /// **'Play as loops'**
  String get markersPlayAsShorts;

  /// No description provided for @markerPlayAsShort.
  ///
  /// In en, this message translates to:
  /// **'Play as loop'**
  String get markerPlayAsShort;

  /// No description provided for @markerMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'Marker options'**
  String get markerMoreOptions;

  /// No description provided for @markersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 marker} other{{count} markers}}'**
  String markersCount(int count);

  /// No description provided for @hideInSwitcherLocked.
  ///
  /// In en, this message translates to:
  /// **'Always on while the app lock is on.'**
  String get hideInSwitcherLocked;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get haptics;

  /// No description provided for @hapticsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get hapticsOff;

  /// No description provided for @hapticsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get hapticsLight;

  /// No description provided for @hapticsNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get hapticsNormal;

  /// No description provided for @feedPreviews.
  ///
  /// In en, this message translates to:
  /// **'Play previews in lists'**
  String get feedPreviews;

  /// No description provided for @previewsOffSummary.
  ///
  /// In en, this message translates to:
  /// **'Previews off'**
  String get previewsOffSummary;

  /// No description provided for @feedPreviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The first fully shown video plays a short preview.'**
  String get feedPreviewsSubtitle;

  /// No description provided for @feedPreviewDelay.
  ///
  /// In en, this message translates to:
  /// **'Preview starts after'**
  String get feedPreviewDelay;

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsValue(double seconds);

  /// No description provided for @markerPreviews.
  ///
  /// In en, this message translates to:
  /// **'Play marker previews'**
  String get markerPreviews;

  /// No description provided for @markerPreviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Markers loop a short clip instead of a still frame.'**
  String get markerPreviewsSubtitle;

  /// No description provided for @previewsWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Only on Wi-Fi'**
  String get previewsWifiOnly;

  /// No description provided for @previewsWifiOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No previews play on mobile data.'**
  String get previewsWifiOnlySubtitle;

  /// No description provided for @previewsHint.
  ///
  /// In en, this message translates to:
  /// **'Previews need Stash\'s animated (WebP) previews, which it doesn\'t create by default. Generate them in Stash under Settings → Tasks → Generate with \"Animated image previews\" and \"Marker animated image previews\".'**
  String get previewsHint;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get appVersion;

  /// No description provided for @appVersionValue.
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build})'**
  String appVersionValue(String version, String build);

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get openSourceLicenses;

  /// No description provided for @openSourceLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Licenses of the packages StashTube uses'**
  String get openSourceLicensesSubtitle;

  /// No description provided for @aboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'A client for Stash servers. Not affiliated with the Stash project.'**
  String get aboutLegalese;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback and bugs'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or share an idea on GitHub'**
  String get feedbackSubtitle;

  /// No description provided for @helpGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and guide'**
  String get helpGuideTitle;

  /// No description provided for @helpGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How to use StashTube, on the website'**
  String get helpGuideSubtitle;

  /// No description provided for @websiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteTitle;

  /// No description provided for @websiteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads and documentation'**
  String get websiteSubtitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the app stores and sends'**
  String get privacyPolicySubtitle;

  /// No description provided for @pinTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong PINs.'**
  String get pinTooManyAttempts;

  /// No description provided for @pinTryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Try again in {time}.'**
  String pinTryAgainIn(String time);

  /// No description provided for @insecureConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted connection'**
  String get insecureConnectionTitle;

  /// No description provided for @insecureConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'{host} is outside your home network and is reached over plain HTTP. Your API key or password and everything you watch can be read along the way. Use https:// or a VPN.'**
  String insecureConnectionBody(String host);

  /// No description provided for @connectAnyway.
  ///
  /// In en, this message translates to:
  /// **'Connect anyway'**
  String get connectAnyway;

  /// No description provided for @castApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'While casting, the cast device receives the stream address including your API key. Other devices on this Wi-Fi may be able to read it.'**
  String get castApiKeyHint;

  /// No description provided for @serverTasks.
  ///
  /// In en, this message translates to:
  /// **'Server tasks'**
  String get serverTasks;

  /// No description provided for @serverTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan, generate, check previews'**
  String get serverTasksSubtitle;

  /// No description provided for @sectionPreviewCheck.
  ///
  /// In en, this message translates to:
  /// **'Previews on the server'**
  String get sectionPreviewCheck;

  /// No description provided for @previewCheckAnimated.
  ///
  /// In en, this message translates to:
  /// **'Animated previews (WebP)'**
  String get previewCheckAnimated;

  /// No description provided for @previewCheckVideo.
  ///
  /// In en, this message translates to:
  /// **'Video previews (MP4)'**
  String get previewCheckVideo;

  /// No description provided for @previewCheckMarkers.
  ///
  /// In en, this message translates to:
  /// **'Marker previews (WebP)'**
  String get previewCheckMarkers;

  /// No description provided for @previewCheckFound.
  ///
  /// In en, this message translates to:
  /// **'Found for {found} of {checked} random samples'**
  String previewCheckFound(int found, int checked);

  /// No description provided for @previewCheckNothing.
  ///
  /// In en, this message translates to:
  /// **'No scenes to check'**
  String get previewCheckNothing;

  /// No description provided for @previewCheckMissingHint.
  ///
  /// In en, this message translates to:
  /// **'Lists and markers play the animated previews, which Stash doesn\'t create by default. Generate them here, or switch the preview format to video in the settings.'**
  String get previewCheckMissingHint;

  /// No description provided for @generateAnimatedPreviews.
  ///
  /// In en, this message translates to:
  /// **'Generate animated previews'**
  String get generateAnimatedPreviews;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @sectionTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get sectionTasks;

  /// No description provided for @taskScan.
  ///
  /// In en, this message translates to:
  /// **'Scan library'**
  String get taskScan;

  /// No description provided for @taskScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finds new and changed files'**
  String get taskScanSubtitle;

  /// No description provided for @taskGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get taskGenerate;

  /// No description provided for @taskGenerateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Previews, sprites, covers and more for files that lack them'**
  String get taskGenerateSubtitle;

  /// No description provided for @taskAutoTag.
  ///
  /// In en, this message translates to:
  /// **'Auto tag'**
  String get taskAutoTag;

  /// No description provided for @taskAutoTagSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assigns performers, studios and tags named in file paths'**
  String get taskAutoTagSubtitle;

  /// No description provided for @taskClean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get taskClean;

  /// No description provided for @taskCleanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes entries of files that no longer exist'**
  String get taskCleanSubtitle;

  /// No description provided for @taskCleanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the entries of missing files from the library? Their ratings, play counts and markers are lost.'**
  String get taskCleanConfirm;

  /// No description provided for @taskScanGenerates.
  ///
  /// In en, this message translates to:
  /// **'Also create for new files'**
  String get taskScanGenerates;

  /// No description provided for @startTask.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTask;

  /// No description provided for @taskStarted.
  ///
  /// In en, this message translates to:
  /// **'Task started on the server'**
  String get taskStarted;

  /// No description provided for @taskFinishedNamed.
  ///
  /// In en, this message translates to:
  /// **'Finished: {task}'**
  String taskFinishedNamed(String task);

  /// No description provided for @taskFailedNamed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {task}'**
  String taskFailedNamed(String task);

  /// No description provided for @sectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get sectionNotifications;

  /// No description provided for @systemNotifications.
  ///
  /// In en, this message translates to:
  /// **'System notifications'**
  String get systemNotifications;

  /// No description provided for @systemNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tells you when a server task you started ends while StashTube is in the background. Only while the system keeps the app running: Android ends it after a while, iOS pauses it soon after you leave it.'**
  String get systemNotificationsSubtitle;

  /// No description provided for @discreetNotifications.
  ///
  /// In en, this message translates to:
  /// **'Discreet notifications'**
  String get discreetNotifications;

  /// No description provided for @discreetNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only “StashTube” and a neutral text, without task or server names. Hidden on the lock screen.'**
  String get discreetNotificationsSubtitle;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications not allowed'**
  String get notificationsDenied;

  /// No description provided for @notificationsDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'StashTube may not show notifications. Allow them in the system settings, then switch them on here again.'**
  String get notificationsDeniedBody;

  /// No description provided for @notificationTaskFinished.
  ///
  /// In en, this message translates to:
  /// **'A task has finished'**
  String get notificationTaskFinished;

  /// No description provided for @notificationTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'A task has failed'**
  String get notificationTaskFailed;

  /// No description provided for @sectionJobs.
  ///
  /// In en, this message translates to:
  /// **'Running tasks'**
  String get sectionJobs;

  /// No description provided for @noJobs.
  ///
  /// In en, this message translates to:
  /// **'No tasks running'**
  String get noJobs;

  /// No description provided for @stopJob.
  ///
  /// In en, this message translates to:
  /// **'Stop task'**
  String get stopJob;

  /// No description provided for @jobReady.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get jobReady;

  /// No description provided for @jobRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get jobRunning;

  /// No description provided for @jobFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get jobFinished;

  /// No description provided for @jobStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping'**
  String get jobStopping;

  /// No description provided for @jobCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get jobCancelled;

  /// No description provided for @jobFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get jobFailed;

  /// No description provided for @optionRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan unchanged files'**
  String get optionRescan;

  /// No description provided for @optionCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers'**
  String get optionCovers;

  /// No description provided for @optionPreviews.
  ///
  /// In en, this message translates to:
  /// **'Video previews (MP4)'**
  String get optionPreviews;

  /// No description provided for @optionImagePreviews.
  ///
  /// In en, this message translates to:
  /// **'Animated previews (WebP)'**
  String get optionImagePreviews;

  /// No description provided for @optionSprites.
  ///
  /// In en, this message translates to:
  /// **'Seek bar thumbnails (sprites)'**
  String get optionSprites;

  /// No description provided for @optionMarkers.
  ///
  /// In en, this message translates to:
  /// **'Marker previews (MP4)'**
  String get optionMarkers;

  /// No description provided for @optionMarkerImagePreviews.
  ///
  /// In en, this message translates to:
  /// **'Marker animated previews (WebP)'**
  String get optionMarkerImagePreviews;

  /// No description provided for @optionMarkerScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Marker screenshots'**
  String get optionMarkerScreenshots;

  /// No description provided for @optionPhashes.
  ///
  /// In en, this message translates to:
  /// **'Perceptual hashes (duplicates)'**
  String get optionPhashes;

  /// No description provided for @previewSource.
  ///
  /// In en, this message translates to:
  /// **'Preview format'**
  String get previewSource;

  /// No description provided for @previewSourceAnimated.
  ///
  /// In en, this message translates to:
  /// **'Animated image (WebP)'**
  String get previewSourceAnimated;

  /// No description provided for @previewSourceVideo.
  ///
  /// In en, this message translates to:
  /// **'Video (MP4)'**
  String get previewSourceVideo;

  /// No description provided for @previewSourceVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Video previews use the phone\'s video decoder and play smoothly; each one opens a short-lived video player of its own. Animated images are decoded frame by frame and can stutter with large previews. Markers keep playing the WebP previews.'**
  String get previewSourceVideoHint;

  /// No description provided for @previewsOnServer.
  ///
  /// In en, this message translates to:
  /// **'Check previews on the server'**
  String get previewsOnServer;

  /// No description provided for @previewsOnServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Whether Stash has created them, and generate missing ones'**
  String get previewsOnServerSubtitle;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introDone.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get introDone;

  /// No description provided for @introProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String introProgress(int current, int total);

  /// No description provided for @introTour.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get introTour;

  /// No description provided for @introTourSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How StashTube works: player, shorts and loops, library'**
  String get introTourSubtitle;

  /// No description provided for @introWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to StashTube'**
  String get introWelcomeTitle;

  /// No description provided for @introWelcomeText.
  ///
  /// In en, this message translates to:
  /// **'Your Stash library, browsed like YouTube. Home shows new and random scenes with filters and sort chips; search finds scenes, images, galleries, performers and studios in one place.'**
  String get introWelcomeText;

  /// No description provided for @introPlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'The player'**
  String get introPlayerTitle;

  /// No description provided for @introPlayerText.
  ///
  /// In en, this message translates to:
  /// **'Tap a video to play it; swipe the player down to keep it running in the mini bar. Double-tap the left or right of the video to skip, hold it for 2× speed, pinch to zoom. Open another video from \"Up next\" and the arrows beside play take you back and forth between them.'**
  String get introPlayerText;

  /// No description provided for @introShortsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shorts and loops'**
  String get introShortsTitle;

  /// No description provided for @introShortsText.
  ///
  /// In en, this message translates to:
  /// **'The Shorts tab has two feeds, switched at its top: Shorts are short (portrait) videos to swipe through. Loops are scene markers, each repeating on its own like a GIF. The tune button picks your favorite tags, the length and \"portrait only\".'**
  String get introShortsText;

  /// No description provided for @introLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library and You'**
  String get introLibraryTitle;

  /// No description provided for @introLibraryText.
  ///
  /// In en, this message translates to:
  /// **'The library holds all scenes, images and galleries. \"You\" collects your history, watch later, groups, markers, performers, studios, tags and stats. Which tabs the bottom bar shows is up to you, in the settings.'**
  String get introLibraryText;

  /// No description provided for @introFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites and ratings'**
  String get introFavoritesTitle;

  /// No description provided for @introFavoritesText.
  ///
  /// In en, this message translates to:
  /// **'Mark performers and studios as favorites and rate them and your scenes with stars. Favorites get their own feed, and long-pressing a tile or tapping its ⋮ shows more actions. You can also edit metadata and create performers, studios, tags and groups.'**
  String get introFavoritesText;

  /// No description provided for @introSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get introSettingsTitle;

  /// No description provided for @introSettingsText.
  ///
  /// In en, this message translates to:
  /// **'Your avatar at the top right switches servers and opens the settings: app lock, previews, how thumbnails fit, haptics, playback and more. This tour is there too, under About.'**
  String get introSettingsText;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewDone;

  /// No description provided for @whatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the latest updates brought'**
  String get whatsNewSubtitle;

  /// No description provided for @whatsNew4Title.
  ///
  /// In en, this message translates to:
  /// **'Videos in galleries, sticky filters and quicker taps'**
  String get whatsNew4Title;

  /// No description provided for @whatsNew4.
  ///
  /// In en, this message translates to:
  /// **'Video files in galleries play in the image viewer, with zoom, double tap to skip and hold for 2×; wide clips turn with the phone.\nPlay a gallery\'s clips as shorts, from the grid or the viewer.\nFilter and sort bars stay at the top of every list, and a Back to top button jumps up long lists.\nDouble tap You in the tab bar to switch servers; swipe an image up for its info.\nFavorites: double tap All for all favorite performers, or a performer for their channel.\nTag pages have filters.'**
  String get whatsNew4;

  /// No description provided for @whatsNew4More.
  ///
  /// In en, this message translates to:
  /// **'Double tap to skip: switching sides takes a new double tap.\nThe Back to top button can be turned off in Settings → Appearance.'**
  String get whatsNew4More;

  /// No description provided for @whatsNew3Title.
  ///
  /// In en, this message translates to:
  /// **'Back where you were, favorites and a safer app lock'**
  String get whatsNew3Title;

  /// No description provided for @whatsNew3.
  ///
  /// In en, this message translates to:
  /// **'Lists keep their place when you turn the phone for fullscreen and come back.\nFavorites: pick All or one performer at the top; a long press opens their channel.\nZooming shows Original and Fill when it snaps, and guide lines where the picture snaps.\nChange the PIN or turn the app lock off with Face ID or your fingerprint, also when you forgot the PIN.\nYour API key and login only go to your server, and a warning shows when a proxy hands out wrong media addresses.'**
  String get whatsNew3;

  /// No description provided for @whatsNew3More.
  ///
  /// In en, this message translates to:
  /// **'The PIN is stored with a much slower hash; your PIN stays the same.\nIf the PIN can\'t be read after a restore, the app stays locked and offers a new PIN with biometrics, or a reset.\nA password in a server address is kept in the device\'s secure storage.\nFewer requests: lists no longer pile up in a cache, and the preview check no longer downloads whole files.'**
  String get whatsNew3More;

  /// No description provided for @whatsNew2Title.
  ///
  /// In en, this message translates to:
  /// **'Subtitles, zoom without black bars and more'**
  String get whatsNew2Title;

  /// No description provided for @whatsNew2.
  ///
  /// In en, this message translates to:
  /// **'Subtitles: pick the captions your Stash has for a video; the language is remembered for the next ones.\nPinch to fill the whole screen without black bars; it snaps at full width and in the center, with a light tick.\nDouble tap to skip shows a half disc over the tapped side that fades in and out.\nVideos can buffer fully before they play, and keep position and picture when you come back to the app.\nA countdown before the next video of a queue starts.\nSave the current frame as an image.'**
  String get whatsNew2;

  /// No description provided for @whatsNew1Title.
  ///
  /// In en, this message translates to:
  /// **'Loops, a new watch page and more'**
  String get whatsNew1Title;

  /// No description provided for @whatsNew1.
  ///
  /// In en, this message translates to:
  /// **'New navigation: Home · Shorts · Search · Library · You.\nLoops: scene markers that repeat on their own. Switch at the top of the Shorts tab.\nA new watch page: rating, O-counter, watch later, marker and more in one bar.\nSearch suggestions while you type.\nDouble tap to skip adds up like on YouTube: 5, 10, 20, 30 seconds …\nBack and forward between the videos you opened, with arrows beside play.\nPerformer and studio pages with tabs: videos, shorts, markers, images, galleries, about.\nFavorites: the newest videos of your favorite performers.'**
  String get whatsNew1;

  /// No description provided for @whatsNew1More.
  ///
  /// In en, this message translates to:
  /// **'The You tab gathers history, watch later, groups and markers.\nSkip step and counting can be set in Settings → Playback.\nStars and favorites for performers and studios.\nCreate performers, studios and groups.\n\"Full video\" from a short continues where the short was.\nOn tablets the video sits beside \"Up next\".\nPicture-in-picture opens in the video\'s shape.\nServer tasks: scan, generate, auto tag and clean.\nA check for missing previews.\nA notification when a server task finishes (optional).\nMarkers with a start and an end on newer Stash versions.\n\"New since your last visit\" on the home page.\nClear playback errors with \"Try again\" and \"Change quality\".\nA banner when the server can\'t be reached; loaded lists stay.\nA simpler login: credentials only when the server asks for them.\nImage details behind the (i) button; swipe down to close an image.\nThe dice on the home page plays a random scene.\nWatch time as a chart in the stats.\nA touch lock in fullscreen.\nOn phones the app stays upright; tilting the phone with a wide video turns it into fullscreen.\nWhile a short plays, only its main buttons show and its text fades out; pause for the rest.\nEdit or delete markers with a long press.\nPortrait scenes show whole in thumbnails, or filled (settings).\nA tour of the app (Settings → About).\nSettings sorted into categories.\nFeedback and bugs straight from Settings → About.'**
  String get whatsNew1More;

  /// No description provided for @whatsNewShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String whatsNewShowMore(int count);

  /// No description provided for @whatsNewShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get whatsNewShowLess;

  /// No description provided for @markerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit marker'**
  String get markerEdit;

  /// No description provided for @markerEditAt.
  ///
  /// In en, this message translates to:
  /// **'Edit marker at {time}'**
  String markerEditAt(String time);

  /// No description provided for @markerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete marker'**
  String get markerDelete;

  /// No description provided for @markerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete marker?'**
  String get markerDeleteTitle;

  /// No description provided for @markerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" at {time} will be removed from the scene.'**
  String markerDeleteConfirm(String title, String time);

  /// No description provided for @markerDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get markerDeleteAction;

  /// No description provided for @markerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Marker deleted'**
  String get markerDeleted;

  /// No description provided for @markerSaved.
  ///
  /// In en, this message translates to:
  /// **'Marker saved'**
  String get markerSaved;

  /// No description provided for @pinLostTitle.
  ///
  /// In en, this message translates to:
  /// **'The PIN is no longer on this device'**
  String get pinLostTitle;

  /// No description provided for @pinLostBody.
  ///
  /// In en, this message translates to:
  /// **'The app lock is on, but its PIN couldn\'t be read from the device\'s secure storage, for example after restoring a backup.'**
  String get pinLostBody;

  /// No description provided for @pinLostBiometricHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID or your fingerprint to choose a new PIN.'**
  String get pinLostBiometricHint;

  /// No description provided for @pinLostResetHint.
  ///
  /// In en, this message translates to:
  /// **'Or reset the app: everything StashTube stored on this device is removed.'**
  String get pinLostResetHint;

  /// No description provided for @resetApp.
  ///
  /// In en, this message translates to:
  /// **'Reset app'**
  String get resetApp;

  /// No description provided for @resetAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset StashTube?'**
  String get resetAppTitle;

  /// No description provided for @resetAppBody.
  ///
  /// In en, this message translates to:
  /// **'All servers, settings, lists and cached images are removed from this device and the app lock is turned off. Nothing changes on your Stash servers.'**
  String get resetAppBody;

  /// No description provided for @chooseNewPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get chooseNewPin;

  /// No description provided for @mediaOriginTitle.
  ///
  /// In en, this message translates to:
  /// **'Images and videos may not load'**
  String get mediaOriginTitle;

  /// No description provided for @mediaOriginBody.
  ///
  /// In en, this message translates to:
  /// **'Stash gives out media addresses on {media}, but StashTube connects to {server}. Your API key or login only goes to {server}, so those requests are sent without it. Behind a reverse proxy, pass on the Host header and set X-Forwarded-Proto.'**
  String mediaOriginBody(String media, String server);

  /// No description provided for @mediaOriginHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get mediaOriginHide;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteFilesWarning.
  ///
  /// In en, this message translates to:
  /// **'The files are gone for good, not only from Stash.'**
  String get deleteFilesWarning;

  /// No description provided for @deleteSceneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete scene?'**
  String get deleteSceneTitle;

  /// No description provided for @deleteScenesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 scene?} other{Delete {count} scenes?}}'**
  String deleteScenesTitle(int count);

  /// No description provided for @deleteSceneMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed from Stash, with its markers and generated previews.'**
  String deleteSceneMessage(String title);

  /// No description provided for @deleteScenesMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The scene will be removed from Stash, with its markers and generated previews.} other{The {count} scenes will be removed from Stash, with their markers and generated previews.}}'**
  String deleteScenesMessage(int count);

  /// No description provided for @deleteSceneFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Also delete the video file from disk} other{Also delete the video files from disk}}'**
  String deleteSceneFiles(int count);

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {error}'**
  String deleteFailed(String error);

  /// No description provided for @scenesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scene deleted} other{{count} scenes deleted}}'**
  String scenesDeleted(int count);

  /// No description provided for @deletePerformerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete performer?'**
  String get deletePerformerTitle;

  /// No description provided for @deleteStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete studio?'**
  String get deleteStudioTitle;

  /// No description provided for @deleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete tag?'**
  String get deleteTagTitle;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete group?'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete gallery?'**
  String get deleteGalleryTitle;

  /// No description provided for @deleteItemMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from Stash. Its scenes stay, without it.'**
  String deleteItemMessage(String name);

  /// No description provided for @deleteGalleryMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from Stash. Its images stay unless you delete the files too.'**
  String deleteGalleryMessage(String name);

  /// No description provided for @deleteGalleryFiles.
  ///
  /// In en, this message translates to:
  /// **'Also delete the zip, or the folder\'s images, from disk'**
  String get deleteGalleryFiles;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String deleted(String name);

  /// No description provided for @mergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge?'**
  String get mergeTitle;

  /// No description provided for @mergeMessage.
  ///
  /// In en, this message translates to:
  /// **'{names} will be merged into {into}: everything they are on moves to {into}, and they are deleted.'**
  String mergeMessage(String names, String into);

  /// No description provided for @mergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeAction;

  /// No description provided for @mergeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t merge: {error}'**
  String mergeFailed(String error);

  /// No description provided for @merged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Merged 1 into {into}} other{Merged {count} into {into}}}'**
  String merged(int count, String into);

  /// No description provided for @mergePerformersInto.
  ///
  /// In en, this message translates to:
  /// **'Merge other performers into this one'**
  String get mergePerformersInto;

  /// No description provided for @mergeTagsInto.
  ///
  /// In en, this message translates to:
  /// **'Merge other tags into this one'**
  String get mergeTagsInto;

  /// No description provided for @deletePerformer.
  ///
  /// In en, this message translates to:
  /// **'Delete performer'**
  String get deletePerformer;

  /// No description provided for @deleteStudio.
  ///
  /// In en, this message translates to:
  /// **'Delete studio'**
  String get deleteStudio;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get deleteTag;

  /// No description provided for @deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get deleteGroup;

  /// No description provided for @deleteGallery.
  ///
  /// In en, this message translates to:
  /// **'Delete gallery'**
  String get deleteGallery;

  /// No description provided for @deleteScene.
  ///
  /// In en, this message translates to:
  /// **'Delete scene'**
  String get deleteScene;

  /// No description provided for @deleteImage.
  ///
  /// In en, this message translates to:
  /// **'Delete image'**
  String get deleteImage;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @setCoverFromFrame.
  ///
  /// In en, this message translates to:
  /// **'Use this frame as cover'**
  String get setCoverFromFrame;

  /// No description provided for @setCoverJob.
  ///
  /// In en, this message translates to:
  /// **'New cover'**
  String get setCoverJob;

  /// No description provided for @coverGenerating.
  ///
  /// In en, this message translates to:
  /// **'Stash is making the new cover'**
  String get coverGenerating;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @notSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get notSelected;

  /// No description provided for @selectScenes.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectScenes;

  /// No description provided for @selectScenesHint.
  ///
  /// In en, this message translates to:
  /// **'To change several scenes at once. Tip: hold a scene.'**
  String get selectScenesHint;

  /// No description provided for @selectionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get selectionClear;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @selectAllLoaded.
  ///
  /// In en, this message translates to:
  /// **'Select all loaded'**
  String get selectAllLoaded;

  /// No description provided for @bulkMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get bulkMoreActions;

  /// No description provided for @bulkRemoveTags.
  ///
  /// In en, this message translates to:
  /// **'Remove tags'**
  String get bulkRemoveTags;

  /// No description provided for @bulkRemoveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Remove} other{Remove {count}}}'**
  String bulkRemoveCount(int count);

  /// No description provided for @bulkNothingToRemove.
  ///
  /// In en, this message translates to:
  /// **'The selected scenes have none.'**
  String get bulkNothingToRemove;

  /// No description provided for @bulkAddPerformers.
  ///
  /// In en, this message translates to:
  /// **'Add performers'**
  String get bulkAddPerformers;

  /// No description provided for @bulkRemovePerformers.
  ///
  /// In en, this message translates to:
  /// **'Remove performers'**
  String get bulkRemovePerformers;

  /// No description provided for @bulkSetStudio.
  ///
  /// In en, this message translates to:
  /// **'Set studio'**
  String get bulkSetStudio;

  /// No description provided for @bulkRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get bulkRate;

  /// No description provided for @bulkRateTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rate 1 scene} other{Rate {count} scenes}}'**
  String bulkRateTitle(int count);

  /// No description provided for @bulkMarkOrganized.
  ///
  /// In en, this message translates to:
  /// **'Mark as organized'**
  String get bulkMarkOrganized;

  /// No description provided for @bulkMarkUnorganized.
  ///
  /// In en, this message translates to:
  /// **'Mark as not organized'**
  String get bulkMarkUnorganized;

  /// No description provided for @bulkSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scene changed} other{{count} scenes changed}}'**
  String bulkSaved(int count);

  /// No description provided for @mergeScenes.
  ///
  /// In en, this message translates to:
  /// **'Merge into one scene'**
  String get mergeScenes;

  /// No description provided for @mergeScenesHint.
  ///
  /// In en, this message translates to:
  /// **'For copies of the same video: one scene with all their files'**
  String get mergeScenesHint;

  /// No description provided for @mergeScenesTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge scenes'**
  String get mergeScenesTitle;

  /// No description provided for @mergeScenesKeep.
  ///
  /// In en, this message translates to:
  /// **'Which one to keep? The others\' files, plays and O\'s move to it, and they are deleted.'**
  String get mergeScenesKeep;

  /// No description provided for @deleteScenesAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete scene} other{Delete {count} scenes}}'**
  String deleteScenesAction(int count);

  /// No description provided for @editImage.
  ///
  /// In en, this message translates to:
  /// **'Edit image'**
  String get editImage;

  /// No description provided for @rateThisImage.
  ///
  /// In en, this message translates to:
  /// **'Rate this image'**
  String get rateThisImage;

  /// No description provided for @setGalleryCover.
  ///
  /// In en, this message translates to:
  /// **'Use as gallery cover'**
  String get setGalleryCover;

  /// No description provided for @galleryCoverSet.
  ///
  /// In en, this message translates to:
  /// **'Gallery cover changed'**
  String get galleryCoverSet;

  /// No description provided for @galleryCoverReset.
  ///
  /// In en, this message translates to:
  /// **'Reset cover'**
  String get galleryCoverReset;

  /// No description provided for @galleryChapterAddHere.
  ///
  /// In en, this message translates to:
  /// **'Start a chapter here'**
  String get galleryChapterAddHere;

  /// No description provided for @galleryChapterNew.
  ///
  /// In en, this message translates to:
  /// **'New chapter at image {index}'**
  String galleryChapterNew(int index);

  /// No description provided for @galleryChapterRename.
  ///
  /// In en, this message translates to:
  /// **'Rename chapter'**
  String get galleryChapterRename;

  /// No description provided for @galleryChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get galleryChapters;

  /// No description provided for @galleryChapterDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete chapter'**
  String get galleryChapterDelete;

  /// No description provided for @galleryChapterDeleted.
  ///
  /// In en, this message translates to:
  /// **'Chapter deleted'**
  String get galleryChapterDeleted;

  /// No description provided for @galleryChapterAt.
  ///
  /// In en, this message translates to:
  /// **'{title}, image {index}'**
  String galleryChapterAt(String title, int index);

  /// No description provided for @galleryChaptersHint.
  ///
  /// In en, this message translates to:
  /// **'Open an image and choose \"Start a chapter here\" in its menu.'**
  String get galleryChaptersHint;

  /// No description provided for @deleteImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete image?'**
  String get deleteImageTitle;

  /// No description provided for @deleteImageMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed from Stash.'**
  String deleteImageMessage(String title);

  /// No description provided for @deleteImageFile.
  ///
  /// In en, this message translates to:
  /// **'Also delete the file from disk'**
  String get deleteImageFile;

  /// No description provided for @imageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Image deleted'**
  String get imageDeleted;

  /// No description provided for @imageMenu.
  ///
  /// In en, this message translates to:
  /// **'Image options'**
  String get imageMenu;

  /// No description provided for @saveFilter.
  ///
  /// In en, this message translates to:
  /// **'Save filter'**
  String get saveFilter;

  /// No description provided for @saveAsNew.
  ///
  /// In en, this message translates to:
  /// **'Save as new'**
  String get saveAsNew;

  /// No description provided for @replaceFilter.
  ///
  /// In en, this message translates to:
  /// **'Replace \"{name}\"'**
  String replaceFilter(String name);

  /// No description provided for @filterSaved.
  ///
  /// In en, this message translates to:
  /// **'Filter \"{name}\" saved'**
  String filterSaved(String name);

  /// No description provided for @renameFilter.
  ///
  /// In en, this message translates to:
  /// **'Rename filter'**
  String get renameFilter;

  /// No description provided for @deleteFilter.
  ///
  /// In en, this message translates to:
  /// **'Delete filter'**
  String get deleteFilter;

  /// No description provided for @deleteFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete filter?'**
  String get deleteFilterTitle;

  /// No description provided for @deleteFilterMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed, in the web UI too. The scenes stay.'**
  String deleteFilterMessage(String name);

  /// No description provided for @savedFilterOptions.
  ///
  /// In en, this message translates to:
  /// **'Rename or delete'**
  String get savedFilterOptions;

  /// No description provided for @duplicatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate scenes'**
  String get duplicatesTitle;

  /// No description provided for @duplicatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copies of the same video, to merge or delete'**
  String get duplicatesSubtitle;

  /// No description provided for @duplicatesExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get duplicatesExact;

  /// No description provided for @duplicatesHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get duplicatesHigh;

  /// No description provided for @duplicatesMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get duplicatesMedium;

  /// No description provided for @duplicatesLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get duplicatesLow;

  /// No description provided for @duplicatesSameLength.
  ///
  /// In en, this message translates to:
  /// **'Same length'**
  String get duplicatesSameLength;

  /// No description provided for @duplicatesNone.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found'**
  String get duplicatesNone;

  /// No description provided for @duplicatesNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Stash compares the videos\' perceptual hashes (phashes). Generate them in the server tasks if they are missing, or lower the accuracy.'**
  String get duplicatesNoneHint;

  /// No description provided for @duplicateGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group of look-alike scenes} other{{count} groups of look-alike scenes}}'**
  String duplicateGroupsCount(int count);

  /// No description provided for @duplicatesBest.
  ///
  /// In en, this message translates to:
  /// **'Best quality'**
  String get duplicatesBest;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String filesCount(int count);

  /// No description provided for @serverVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Stash {version}'**
  String serverVersionLabel(String version);

  /// No description provided for @serverVersionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Stash'**
  String get serverVersionUnknown;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: {version}'**
  String updateAvailable(String version);

  /// No description provided for @updateNone.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get updateNone;

  /// No description provided for @updateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates'**
  String get updateUnknown;

  /// No description provided for @databaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get databaseLabel;

  /// No description provided for @databaseSchema.
  ///
  /// In en, this message translates to:
  /// **'Schema version {version}'**
  String databaseSchema(int version);

  /// No description provided for @migrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Migrate the database?'**
  String get migrateTitle;

  /// No description provided for @migrateMessage.
  ///
  /// In en, this message translates to:
  /// **'Stash was updated and its database needs migrating to the new version. Stash backs up the database first. This can take a while; keep Stash running meanwhile.'**
  String get migrateMessage;

  /// No description provided for @migrateMessageSchemas.
  ///
  /// In en, this message translates to:
  /// **'Stash was updated and its database needs migrating from schema {from} to {to}. Stash backs up the database first. This can take a while; keep Stash running meanwhile.'**
  String migrateMessageSchemas(int from, int to);

  /// No description provided for @migrateAction.
  ///
  /// In en, this message translates to:
  /// **'Migrate'**
  String get migrateAction;

  /// No description provided for @migrateRunning.
  ///
  /// In en, this message translates to:
  /// **'Migrating the database…'**
  String get migrateRunning;

  /// No description provided for @migrateRunningHint.
  ///
  /// In en, this message translates to:
  /// **'Keep Stash running. The app goes on once the server is ready.'**
  String get migrateRunningHint;

  /// No description provided for @migrateLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'This is taking a while. You can close this; the migration goes on on the server.'**
  String get migrateLeaveHint;

  /// No description provided for @migrateLeft.
  ///
  /// In en, this message translates to:
  /// **'The migration may still be running on the server.'**
  String get migrateLeft;

  /// No description provided for @migrateDone.
  ///
  /// In en, this message translates to:
  /// **'Database migrated'**
  String get migrateDone;

  /// No description provided for @migrateFailed.
  ///
  /// In en, this message translates to:
  /// **'The migration failed: {error}'**
  String migrateFailed(String error);

  /// No description provided for @migrateBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'The database needs migrating'**
  String get migrateBannerTitle;

  /// No description provided for @migrateBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Stash was updated. Until its database is migrated, the server shows nothing.'**
  String get migrateBannerBody;

  /// No description provided for @backupDatabase.
  ///
  /// In en, this message translates to:
  /// **'Back up database'**
  String get backupDatabase;

  /// No description provided for @backupDatabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A copy in Stash\'s backup folder'**
  String get backupDatabaseSubtitle;

  /// No description provided for @backupDatabaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stash saves a copy of its database in its backup folder (by default next to the database).'**
  String get backupDatabaseConfirm;

  /// No description provided for @backupAction.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupAction;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Database backed up'**
  String get backupDone;

  /// No description provided for @optimiseDatabase.
  ///
  /// In en, this message translates to:
  /// **'Optimize database'**
  String get optimiseDatabase;

  /// No description provided for @optimiseDatabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compacts it and refreshes its statistics'**
  String get optimiseDatabaseSubtitle;

  /// No description provided for @optimiseDatabaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stash compacts the database and refreshes its statistics. On a large library this takes a few minutes, during which Stash may be slow.'**
  String get optimiseDatabaseConfirm;

  /// No description provided for @serverLog.
  ///
  /// In en, this message translates to:
  /// **'Server log'**
  String get serverLog;

  /// No description provided for @serverLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stash\'s recent messages'**
  String get serverLogSubtitle;

  /// No description provided for @serverLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages at this level'**
  String get serverLogEmpty;

  /// No description provided for @logDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get logDebug;

  /// No description provided for @logInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get logInfo;

  /// No description provided for @logWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get logWarning;

  /// No description provided for @logError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get logError;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @stopAllJobs.
  ///
  /// In en, this message translates to:
  /// **'Stop all'**
  String get stopAllJobs;

  /// No description provided for @whatsNew5Title.
  ///
  /// In en, this message translates to:
  /// **'Manage your library'**
  String get whatsNew5Title;

  /// No description provided for @whatsNew5.
  ///
  /// In en, this message translates to:
  /// **'Hold a scene to select several, then tag, rate, set the studio or delete them at once.\nDelete scenes, images, galleries, performers, studios, tags and groups, their files too if you like.\nRate images, count O\'s and edit their details from the image viewer\'s ⋮.\nSave the current filter as a chip (in the web UI too); hold a chip to rename or delete it.\nDuplicate scenes: find copies of the same video, then keep the best or merge them.\nAfter a Stash update, migrate its database right from the app.'**
  String get whatsNew5;

  /// No description provided for @whatsNew5More.
  ///
  /// In en, this message translates to:
  /// **'Use the frame on screen as the scene\'s cover (More in the player).\nGallery chapters, and any image as the gallery\'s cover.\nMerge performers or tags into one (edit → merge).\nServer tasks: Stash version and updates, the server log, database backup and optimization, stop all jobs.'**
  String get whatsNew5More;

  /// No description provided for @filterPerformersAllOf.
  ///
  /// In en, this message translates to:
  /// **'Performers (all of)'**
  String get filterPerformersAllOf;

  /// No description provided for @filterChoosePerformers.
  ///
  /// In en, this message translates to:
  /// **'Choose performers'**
  String get filterChoosePerformers;

  /// No description provided for @filterStudiosAnyOf.
  ///
  /// In en, this message translates to:
  /// **'Studios (any of, with sub-studios)'**
  String get filterStudiosAnyOf;

  /// No description provided for @filterAddStudio.
  ///
  /// In en, this message translates to:
  /// **'Add studio'**
  String get filterAddStudio;

  /// No description provided for @filterWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get filterWatched;

  /// No description provided for @filterUnwatched.
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get filterUnwatched;

  /// No description provided for @cleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean-up stack'**
  String get cleanupTitle;

  /// No description provided for @cleanupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Go through scenes that aren\'t organized yet'**
  String get cleanupSubtitle;

  /// No description provided for @cleanupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get cleanupSkip;

  /// No description provided for @cleanupOpenInPlayer.
  ///
  /// In en, this message translates to:
  /// **'Open in player'**
  String get cleanupOpenInPlayer;

  /// No description provided for @cleanupKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get cleanupKeep;

  /// No description provided for @cleanupRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get cleanupRating;

  /// No description provided for @cleanupMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for deletion'**
  String get cleanupMarked;

  /// No description provided for @cleanupPosition.
  ///
  /// In en, this message translates to:
  /// **'{position} of {total}'**
  String cleanupPosition(int position, int total);

  /// No description provided for @cleanupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to clean up'**
  String get cleanupEmpty;

  /// No description provided for @cleanupEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Every scene is marked organized.'**
  String get cleanupEmptyHint;

  /// No description provided for @cleanupDone.
  ///
  /// In en, this message translates to:
  /// **'That was the whole stack'**
  String get cleanupDone;

  /// No description provided for @cleanupDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Skipped scenes are back the next time you open it.'**
  String get cleanupDoneHint;

  /// No description provided for @cleanupReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review 1 marked scene} other{Review {count} marked scenes}}'**
  String cleanupReview(int count);

  /// No description provided for @cleanupReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Marked for deletion'**
  String get cleanupReviewTitle;

  /// No description provided for @cleanupNothingMarked.
  ///
  /// In en, this message translates to:
  /// **'Nothing marked for deletion'**
  String get cleanupNothingMarked;

  /// No description provided for @markerReel.
  ///
  /// In en, this message translates to:
  /// **'Marker reel'**
  String get markerReel;

  /// No description provided for @playMarkerReel.
  ///
  /// In en, this message translates to:
  /// **'Play marker reel'**
  String get playMarkerReel;

  /// No description provided for @reelPart.
  ///
  /// In en, this message translates to:
  /// **'Reel {index}/{total}'**
  String reelPart(int index, int total);

  /// No description provided for @previousPart.
  ///
  /// In en, this message translates to:
  /// **'Previous part'**
  String get previousPart;

  /// No description provided for @nextPart.
  ///
  /// In en, this message translates to:
  /// **'Next part'**
  String get nextPart;

  /// No description provided for @leaveReel.
  ///
  /// In en, this message translates to:
  /// **'Full video'**
  String get leaveReel;

  /// No description provided for @skipMarked.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipMarked;

  /// No description provided for @skipSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip marked parts'**
  String get skipSettingsTitle;

  /// No description provided for @skipNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags chosen'**
  String get skipNoTags;

  /// No description provided for @skipTagsHint.
  ///
  /// In en, this message translates to:
  /// **'While the video is inside a marker with one of these tags, the player shows a Skip button.'**
  String get skipTagsHint;

  /// No description provided for @skipChooseTags.
  ///
  /// In en, this message translates to:
  /// **'Choose tags'**
  String get skipChooseTags;

  /// No description provided for @skipAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Skip automatically'**
  String get skipAutomatically;

  /// No description provided for @skipAutomaticallySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jumps over these parts without asking. Seek back into one to watch it.'**
  String get skipAutomaticallySubtitle;

  /// No description provided for @sectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get sectionBackup;

  /// No description provided for @backupSummary.
  ///
  /// In en, this message translates to:
  /// **'Export and import settings'**
  String get backupSummary;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get backupExport;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save them and your Watch later lists to a file'**
  String get backupExportSubtitle;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import settings'**
  String get backupImport;

  /// No description provided for @backupImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From a file you exported before'**
  String get backupImportSubtitle;

  /// No description provided for @backupContents.
  ///
  /// In en, this message translates to:
  /// **'The file holds your app settings, the Watch later lists and shorts settings, with the names and addresses of their servers.\nIt never holds API keys, passwords, logins or your PIN. The app lock, app icon and search history stay on this device.'**
  String get backupContents;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import settings?'**
  String get backupImportTitle;

  /// No description provided for @backupApply.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupApply;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Settings imported'**
  String get backupImported;

  /// No description provided for @backupNothingToChange.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change: this device already has it all.'**
  String get backupNothingToChange;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn’t a StashTube backup, or it is damaged.'**
  String get backupInvalid;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of StashTube. Update the app first.'**
  String get backupNewer;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn’t work: {error}'**
  String backupFailed(String error);

  /// No description provided for @backupSettingsChange.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting changes} other{{count} settings change}}'**
  String backupSettingsChange(int count);

  /// No description provided for @backupWatchLaterAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video is added to Watch later} other{{count} videos are added to Watch later}}'**
  String backupWatchLaterAdded(int count);

  /// No description provided for @backupShortsSettings.
  ///
  /// In en, this message translates to:
  /// **'Shorts settings are replaced'**
  String get backupShortsSettings;

  /// No description provided for @backupSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get backupSkipped;

  /// No description provided for @backupUnknownServers.
  ///
  /// In en, this message translates to:
  /// **'Not saved on this device: {servers}. Add them with the same address, then import again.'**
  String backupUnknownServers(String servers);

  /// No description provided for @backupDefault.
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get backupDefault;

  /// No description provided for @backupOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get backupOn;

  /// No description provided for @backupOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get backupOff;

  /// No description provided for @backupTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get backupTheme;

  /// No description provided for @backupLibraryView.
  ///
  /// In en, this message translates to:
  /// **'Library view'**
  String get backupLibraryView;

  /// No description provided for @backupSubtitleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Subtitle language'**
  String get backupSubtitleLanguage;

  /// No description provided for @backupShortsMode.
  ///
  /// In en, this message translates to:
  /// **'Shorts or loops'**
  String get backupShortsMode;

  /// No description provided for @qrShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get qrShowTitle;

  /// No description provided for @qrShowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add this server on another device'**
  String get qrShowSubtitle;

  /// No description provided for @qrScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get qrScan;

  /// No description provided for @qrScannerHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a server’s QR code'**
  String get qrScannerHint;

  /// No description provided for @qrScanHint.
  ///
  /// In en, this message translates to:
  /// **'On the other device, open StashTube and tap “Scan QR code”.'**
  String get qrScanHint;

  /// No description provided for @qrCodeFor.
  ///
  /// In en, this message translates to:
  /// **'QR code of {name}'**
  String qrCodeFor(String name);

  /// No description provided for @qrKeyInclude.
  ///
  /// In en, this message translates to:
  /// **'Include API key'**
  String get qrKeyInclude;

  /// No description provided for @qrKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Include the API key?'**
  String get qrKeyTitle;

  /// No description provided for @qrKeyWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone who scans or photographs this code gets full access to your server. Only show it to devices you trust.'**
  String get qrKeyWarning;

  /// No description provided for @qrKeyShown.
  ///
  /// In en, this message translates to:
  /// **'This code contains your API key.'**
  String get qrKeyShown;

  /// No description provided for @qrNoPassword.
  ///
  /// In en, this message translates to:
  /// **'Username and password are never part of the code. Sign in on the other device.'**
  String get qrNoPassword;

  /// No description provided for @qrFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the QR code. Check the address, then connect.'**
  String get qrFilled;

  /// No description provided for @qrFilledWithKey.
  ///
  /// In en, this message translates to:
  /// **'Address and API key filled in from the QR code. Check the address, then connect.'**
  String get qrFilledWithKey;

  /// No description provided for @qrUnknown.
  ///
  /// In en, this message translates to:
  /// **'This QR code doesn’t describe a Stash server.'**
  String get qrUnknown;

  /// No description provided for @qrCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'StashTube may not use the camera. Allow it in the system settings.'**
  String get qrCameraDenied;

  /// No description provided for @qrCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera can’t be opened.'**
  String get qrCameraUnavailable;

  /// No description provided for @whatsNew10Title.
  ///
  /// In en, this message translates to:
  /// **'Clean up, skip and take along'**
  String get whatsNew10Title;

  /// No description provided for @whatsNew10.
  ///
  /// In en, this message translates to:
  /// **'Filter scenes by unwatched, performers and studios\nClean-up stack on the You page: rate, tag and organize scenes one by one, with a preview that jumps through each scene\nPlay only a video\'s marked parts, one after another: Marker reel above its markers.\nSkip intros and more: pick the tags in Settings → Playback.\nTap the library’s title to switch between scenes, images, performers, tags, your history and more.\nBack up your settings and Watch later lists to a file and import them on another device (Settings → Backup).'**
  String get whatsNew10;

  /// No description provided for @whatsNew10More.
  ///
  /// In en, this message translates to:
  /// **'Add a server by scanning its QR code (Settings → Server → Show QR code).\nHold the app icon for a random video, shorts, watch later or search.\nChoose Longest or Shortest in the sort bar above the videos.\nThe library opens on the view you picked last.\nSave the order with a filter to use it again in StashTube or Stash.\nSettings → About now links to the privacy policy.'**
  String get whatsNew10More;

  /// No description provided for @whatsNew11Title.
  ///
  /// In en, this message translates to:
  /// **'More reliable, also when casting'**
  String get whatsNew11Title;

  /// No description provided for @whatsNew11.
  ///
  /// In en, this message translates to:
  /// **'More reliable: your place in a video, saved filters and groups are no longer lost, and slow servers get more time to answer.\nCasting: closing the player also ends the video on the TV, and a list goes on with the next video there.'**
  String get whatsNew11;

  /// No description provided for @whatsNew11More.
  ///
  /// In en, this message translates to:
  /// **'Removing tags or performers from several scenes: nothing is ticked at first, you pick what goes.\nMany fixes: subtitles stay on when you change the quality, back ends a selection instead of leaving the app, long lists no longer skip entries, and more works with a screen reader.\nEasier on slow servers: the app asks them less often, and previews stop when nobody can see them.'**
  String get whatsNew11More;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
