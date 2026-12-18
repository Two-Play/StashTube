import '../data/models/list_queries.dart';
import '../data/models/scene_filter.dart';
import '../data/models/server_task.dart';
import '../features/shorts/shorts_settings.dart';
import 'gen/app_localizations.dart';

// Display names of the data models' choices. The models themselves stay
// free of UI texts.

extension SceneSortLabel on SceneSort {
  String label(AppLocalizations l) => switch (this) {
        SceneSort.recentlyAdded => l.sortRecentlyAdded,
        SceneSort.newest => l.sortNewest,
        SceneSort.random => l.sortShuffle,
        SceneSort.topRated => l.sortTopRated,
        SceneSort.longest => l.sortLongest,
        SceneSort.shortest => l.sortShortest,
        SceneSort.mostPlayed => l.sortMostPlayed,
        SceneSort.lastPlayed => l.sortRecentlyWatched,
        SceneSort.title => l.sortAlphabetical,
        SceneSort.groupOrder => l.sortGroupOrder,
      };
}

extension PerformerSortLabel on PerformerSort {
  String label(AppLocalizations l) => switch (this) {
        PerformerSort.name => l.sortName,
        PerformerSort.mostScenes => l.sortMostScenes,
        PerformerSort.favorites => l.sortFavorites,
        PerformerSort.random => l.sortShuffle,
      };
}

extension ImageSortLabel on ImageSort {
  String label(AppLocalizations l) => switch (this) {
        ImageSort.recentlyAdded => l.sortRecentlyAdded,
        ImageSort.newest => l.sortNewest,
        ImageSort.random => l.sortShuffle,
        ImageSort.topRated => l.sortTopRated,
        ImageSort.title => l.sortAlphabetical,
        ImageSort.path => l.sortFileName,
      };
}

extension GallerySortLabel on GallerySort {
  String label(AppLocalizations l) => switch (this) {
        GallerySort.recentlyAdded => l.sortRecentlyAdded,
        GallerySort.newest => l.sortNewest,
        GallerySort.random => l.sortShuffle,
        GallerySort.mostImages => l.sortMostImages,
        GallerySort.title => l.sortAlphabetical,
      };
}

extension MarkerSortLabel on MarkerSort {
  String label(AppLocalizations l) => switch (this) {
        MarkerSort.recentlyAdded => l.sortRecentlyAdded,
        MarkerSort.random => l.sortShuffle,
        MarkerSort.title => l.sortAlphabetical,
      };
}

extension TagSortLabel on TagSort {
  String label(AppLocalizations l) => switch (this) {
        TagSort.mostScenes => l.sortMostScenes,
        TagSort.name => l.sortAlphabetical,
        TagSort.recentlyAdded => l.sortRecentlyAdded,
      };
}

extension DurationFilterLabel on DurationFilter {
  String label(AppLocalizations l) => switch (this) {
        DurationFilter.any => l.durationAny,
        DurationFilter.short => l.durationShort,
        DurationFilter.medium => l.durationMedium,
        DurationFilter.long => l.durationLong,
      };
}

extension ResolutionFilterLabel on ResolutionFilter {
  String label(AppLocalizations l) => switch (this) {
        ResolutionFilter.any => l.resolutionAny,
        ResolutionFilter.hd => '720p+',
        ResolutionFilter.fullHd => '1080p+',
        ResolutionFilter.uhd => '4K+',
      };
}

extension ShortsLengthLabel on ShortsLength {
  String label(AppLocalizations l) => switch (this) {
        ShortsLength.oneMinute => l.shortsLengthOneMinute,
        ShortsLength.threeMinutes => l.shortsLengthThreeMinutes,
        ShortsLength.tenMinutes => l.shortsLengthTenMinutes,
        ShortsLength.any => l.durationAny,
      };
}

extension JobStateLabel on JobState {
  String label(AppLocalizations l) => switch (this) {
        JobState.ready => l.jobReady,
        JobState.running => l.jobRunning,
        JobState.finished => l.jobFinished,
        JobState.stopping => l.jobStopping,
        JobState.cancelled => l.jobCancelled,
        JobState.failed => l.jobFailed,
      };
}

extension ScanOptionLabel on ScanOption {
  String label(AppLocalizations l) => switch (this) {
        ScanOption.rescan => l.optionRescan,
        ScanOption.covers => l.optionCovers,
        ScanOption.previews => l.optionPreviews,
        ScanOption.imagePreviews => l.optionImagePreviews,
        ScanOption.sprites => l.optionSprites,
        ScanOption.phashes => l.optionPhashes,
      };
}

extension GenerateOptionLabel on GenerateOption {
  String label(AppLocalizations l) => switch (this) {
        GenerateOption.covers => l.optionCovers,
        GenerateOption.previews => l.optionPreviews,
        GenerateOption.imagePreviews => l.optionImagePreviews,
        GenerateOption.sprites => l.optionSprites,
        GenerateOption.markers => l.optionMarkers,
        GenerateOption.markerImagePreviews => l.optionMarkerImagePreviews,
        GenerateOption.markerScreenshots => l.optionMarkerScreenshots,
        GenerateOption.phashes => l.optionPhashes,
      };
}

extension ShortsModeLabel on ShortsMode {
  String label(AppLocalizations l) => switch (this) {
        ShortsMode.shorts => l.shortsModeShorts,
        ShortsMode.loops => l.shortsModeLoops,
      };
}
