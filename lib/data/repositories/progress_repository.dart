import '../models/progress.dart';

/// Loads and persists the user's reading progress.
abstract interface class ProgressRepository {
  /// Returns an empty progress snapshot when nothing has been saved yet.
  Future<Progress> loadProgress();

  /// Replaces the persisted progress snapshot.
  Future<void> saveProgress(Progress progress);
}
