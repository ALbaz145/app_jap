import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/progress.dart';
import '../models/progress_exception.dart';
import 'progress_repository.dart';

/// SharedPreferences-backed storage for the minimal reading progress snapshot.
class SharedPreferencesProgressRepository implements ProgressRepository {
  factory SharedPreferencesProgressRepository({
    SharedPreferences? preferences,
  }) => SharedPreferencesProgressRepository._(preferences);

  SharedPreferencesProgressRepository._(this._preferences);

  static const storageKey = 'reading_progress_v1';

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _store async =>
      _preferences ?? await SharedPreferences.getInstance();

  @override
  Future<Progress> loadProgress() async {
    try {
      final json = (await _store).getString(storageKey);
      if (json == null) return Progress.empty;

      final decoded = jsonDecode(json);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Progress data must be a JSON object.');
      }
      return Progress.fromJson(decoded);
    } catch (error, stackTrace) {
      throw ProgressException(
        message: 'Could not load saved reading progress.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveProgress(Progress progress) async {
    try {
      final saved = await (await _store).setString(
        storageKey,
        jsonEncode(progress.toJson()),
      );
      if (!saved) {
        throw StateError('SharedPreferences rejected the progress write.');
      }
    } catch (error, stackTrace) {
      throw ProgressException(
        message: 'Could not save reading progress.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
