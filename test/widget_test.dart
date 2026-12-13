import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/main.dart';

void main() {
  testWidgets('MainApp renders the hello world screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Hello World!'), findsOneWidget);
  });
}
