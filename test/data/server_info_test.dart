import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/duplicates.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/models/server_info.dart';
import 'package:stash_app_mobile/features/duplicates/duplicates_page.dart';

void main() {
  test('a release is newer by its version numbers, whatever the prefix', () {
    const release = StashRelease(version: 'v0.31.2');
    expect(release.isNewerThan('v0.31.1'), isTrue);
    expect(release.isNewerThan('0.30.9-40-gabcdef'), isTrue);
    expect(release.isNewerThan('v0.31.2'), isFalse);
    expect(release.isNewerThan('v0.32.0'), isFalse);
    expect(release.isNewerThan('v1.0.0'), isFalse);
    // Unreadable (a development build): no update claimed.
    expect(release.isNewerThan('demo'), isFalse);
    expect(release.isNewerThan(null), isFalse);
    expect(const StashRelease(version: 'latest').isNewerThan('v0.1.0'), isFalse);
  });

  test('the best duplicate has the most pixels, then the highest bit rate, then the largest file', () {
    DuplicateScene copy(String id, {int width = 1280, int height = 720, int? bitRate, double? size}) => DuplicateScene(
      scene: Scene(id: id, title: id),
      files: [SceneFile(path: '/$id.mp4', width: width, height: height, bitRate: bitRate, size: size)],
    );
    expect(bestOf([copy('a'), copy('b', width: 1920, height: 1080), copy('c')]).scene.id, 'b');
    expect(bestOf([copy('a', bitRate: 2000000), copy('b', bitRate: 5000000)]).scene.id, 'b');
    expect(bestOf([copy('a', size: 10), copy('b', size: 20)]).scene.id, 'b');
    // All equal: the first one.
    expect(bestOf([copy('a'), copy('b')]).scene.id, 'a');
  });

  test('the update opens the release page, never the download', () {
    expect(const StashRelease(version: 'v0.31.2').pageUrl, 'https://github.com/stashapp/stash/releases/tag/v0.31.2');
    expect(const StashRelease(version: '0.31.2').pageUrl, 'https://github.com/stashapp/stash/releases/tag/v0.31.2');
    expect(const StashRelease(version: 'latest').pageUrl, 'https://github.com/stashapp/stash/releases/latest');
  });
}
