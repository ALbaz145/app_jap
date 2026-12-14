import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/settings_exception.dart';

void main() {
  test('retains the message, cause, and stack trace', () {
    final cause = StateError('storage unavailable');
    final stackTrace = StackTrace.current;
    final exception = SettingsException(
      message: 'Could not load preferences.',
      cause: cause,
      stackTrace: stackTrace,
    );

    expect(exception.message, 'Could not load preferences.');
    expect(exception.cause, same(cause));
    expect(exception.stackTrace, same(stackTrace));
  });

  test('formats a useful diagnostic string', () {
    const exception = SettingsException(
      message: 'Could not save setting.',
      cause: FormatException('invalid value'),
      stackTrace: StackTrace.empty,
    );

    expect(
      exception.toString(),
      'SettingsException: Could not save setting. Cause: FormatException: invalid value',
    );
  });
}
