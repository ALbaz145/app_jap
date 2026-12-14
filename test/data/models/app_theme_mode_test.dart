import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/app_theme_mode.dart';

void main() {
  test('serializes every supported value as a stable string', () {
    expect(AppThemeMode.system.toJson(), 'system');
    expect(AppThemeMode.light.toJson(), 'light');
    expect(AppThemeMode.dark.toJson(), 'dark');
  });

  test('restores every supported value', () {
    expect(AppThemeMode.fromJson('system'), AppThemeMode.system);
    expect(AppThemeMode.fromJson('light'), AppThemeMode.light);
    expect(AppThemeMode.fromJson('dark'), AppThemeMode.dark);
  });

  test('rejects malformed or unknown persisted values', () {
    expect(() => AppThemeMode.fromJson(null), throwsFormatException);
    expect(() => AppThemeMode.fromJson(1), throwsFormatException);
    expect(() => AppThemeMode.fromJson('automatic'), throwsFormatException);
    expect(
      () => AppThemeMode.fromJson('{"mode":"dark"}'),
      throwsFormatException,
    );
  });
}
