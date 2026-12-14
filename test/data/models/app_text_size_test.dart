import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/app_text_size.dart';

void main() {
  group('AppTextSize', () {
    test('exposes the expected scale factors', () {
      expect(AppTextSize.small.scaleFactor, 0.9);
      expect(AppTextSize.medium.scaleFactor, 1.0);
      expect(AppTextSize.large.scaleFactor, 1.2);
    });

    test('serializes every value using its stable enum name', () {
      expect(AppTextSize.small.toJson(), 'small');
      expect(AppTextSize.medium.toJson(), 'medium');
      expect(AppTextSize.large.toJson(), 'large');
    });

    test('restores every known value', () {
      expect(AppTextSize.fromJson('small'), AppTextSize.small);
      expect(AppTextSize.fromJson('medium'), AppTextSize.medium);
      expect(AppTextSize.fromJson('large'), AppTextSize.large);
    });

    test('uses the medium default for unknown persisted values', () {
      expect(AppTextSize.fromJson(''), AppTextSize.medium);
      expect(AppTextSize.fromJson('extra-large'), AppTextSize.medium);
      expect(AppTextSize.fromJson('LARGE'), AppTextSize.medium);
    });
  });
}
