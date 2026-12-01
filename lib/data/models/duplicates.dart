import '../../core/api/documents/scenes.graphql.dart';
import 'scene.dart';
import 'scene_details.dart';

/// A scene in a group of look-alike videos, with its files to compare
/// (size, resolution, bit rate).
class DuplicateScene {
  const DuplicateScene({required this.scene, this.files = const []});

  final Scene scene;
  final List<SceneFile> files;

  SceneFile? get file => files.firstOrNull;

  factory DuplicateScene.fromGraphql(Query$FindDuplicateScenes$findDuplicateScenes s) =>
      DuplicateScene(scene: Scene.fromFields(s), files: [for (final f in s.files) SceneFile.fromGraphql(f)]);
}

/// How alike the videos must look: Stash's perceptual-hash distance.
enum DuplicateAccuracy {
  exact(0),
  high(4),
  medium(8),
  low(10);

  const DuplicateAccuracy(this.distance);

  final int distance;
}
