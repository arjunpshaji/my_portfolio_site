import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:provider/provider.dart';

Widget _buildTestApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => PortfolioProvider()..loadData(),
      ),
    ],
    child: const PortfolioApp(),
  );
}

void main() {
  testWidgets('Portfolio renders cleanly on desktop without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Arjun P Shaji'), findsWidgets);
    expect(find.text('About'), findsWidgets);
    expect(find.text('Experience'), findsWidgets);
    expect(find.text('Toolkit'), findsOneWidget);
    expect(find.text('Selected Work'), findsOneWidget);
    expect(find.text('PDF Invoice Generator'), findsOneWidget);
    expect(find.text('SimplyDate'), findsOneWidget);
    expect(find.text('Start a conversation.'), findsOneWidget);
    expect(find.text('imarjunpshaji@gmail.com'), findsOneWidget);

    // Verify metrics strip was removed
    expect(find.text('Years Experience'), findsNothing);
    expect(find.text('Clean Architecture'), findsNothing);

    // Verify skill category filtering works
    final stateTab = find.text('State Management').first;
    await tester.ensureVisible(stateTab);
    await tester.pumpAndSettle();
    await tester.tap(stateTab);
    await tester.pumpAndSettle();
    expect(find.text('Riverpod'), findsOneWidget);
    expect(find.text('Bloc'), findsOneWidget);
    expect(find.text('Bootstrap'), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Portfolio renders cleanly on mobile without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Arjun P Shaji'), findsWidgets);
    expect(find.text('View Selected Work'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.text('PDF Invoice Generator'), findsOneWidget);
    expect(find.text('SimplyDate'), findsOneWidget);

    // Open mobile navigation menu sheet
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.text('01'), findsWidgets);
    expect(find.text('04'), findsWidgets);

    expect(tester.takeException(), isNull);
  });
}
