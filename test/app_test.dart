import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/main.dart' as app;

void main() {
  testWidgets('app boots and shows the initial Lessons screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: app.MainApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No lessons yet'), findsOneWidget);
    expect(
      find.text(
        'Chapters and sections of the guide will be listed here '
        'once the content is available.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('navigates between the three bottom destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: app.MainApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No lessons yet'), findsNothing);
    expect(find.text('Nothing completed yet'), findsOneWidget);
    expect(find.text('Progress'), findsWidgets);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No lessons yet'), findsOneWidget);
    expect(find.text('Lessons'), findsWidgets);
  });

  testWidgets('main() starts the application', (WidgetTester tester) async {
    app.main();

    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No lessons yet'), findsOneWidget);
  });
}
