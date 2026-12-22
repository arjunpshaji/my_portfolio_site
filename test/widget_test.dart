import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:provider/provider.dart';

Widget _buildTestApp({ThemeController? themeController}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => PortfolioProvider()..loadData(),
      ),
      ChangeNotifierProvider(
        create: (_) => themeController ?? ThemeController(),
      ),
    ],
    child: const PortfolioApp(),
  );
}

void main() {
  testWidgets('Brutalist editorial portfolio renders cleanly on desktop', (
    WidgetTester tester,
  ) async {
    final themeController = ThemeController();
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(themeController: themeController));
    // Use bounded pump instead of pumpAndSettle because DisplayMarquee repeats
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ARJUN P SHAJI'), findsWidgets);
    expect(find.text('[ INTRO ]'), findsOneWidget);
    expect(find.text('[ FIG. 00 · LAYER STACK ]'), findsOneWidget);
    expect(find.text('ASSEMBLED'), findsOneWidget);
    // Scroll metrics strip into view so ScrollCounterText counts cleanly to 3+
    final metricsLabel = find.text('YEARS EXPERIENCE');
    await Scrollable.ensureVisible(
      tester.element(metricsLabel),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('3+'), findsOneWidget);
    expect(find.text('SELECTED WORK'), findsOneWidget);
    expect(find.text('PDF INVOICE GENERATOR'), findsOneWidget);
    // Appears in both Selected Work slab and navbar LATEST cell on desktop
    expect(find.text('SIMPLYDATE'), findsWidgets);
    // Ensure project slab contents actually have positive rendered height
    expect(
      tester.getSize(find.text('PDF INVOICE GENERATOR')).height,
      greaterThan(10),
    );
    expect(
      tester.getSize(find.text('SIMPLYDATE').first).height,
      greaterThan(10),
    );
    expect(find.text('EXPERIENCE'), findsWidgets);
    expect(find.text("LET'S TALK"), findsOneWidget);
    expect(find.text('IMARJUNPSHAJI@GMAIL.COM'), findsOneWidget);

    // Toggle isometric hairline blueprint lock state
    final stackFinder = find.text('ASSEMBLED');
    await Scrollable.ensureVisible(
      tester.element(stackFinder),
      alignment: 0.3,
    );
    await tester.pump(const Duration(milliseconds: 100));
    final canvasFinder = find.descendant(
      of: find.byKey(const ValueKey('isometric_stack_canvas')),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(canvasFinder.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('EXPLODED'), findsOneWidget);

    // Toggle dark -> light mode via navbar light switch
    expect(themeController.isDark, isTrue);
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(themeController.isDark, isFalse);

    // Toggle back to dark mode
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(themeController.isDark, isTrue);

    // Filter toolkit by STATE (scroll clear of fixed 64px frosted navbar)
    final stateTab = find.text('STATE').first;
    await tester.ensureVisible(stateTab);
    await Scrollable.ensureVisible(
      tester.element(stateTab),
      alignment: 0.3,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(stateTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('RIVERPOD'), findsWidgets);
    expect(find.text('BLOC'), findsOneWidget);
    expect(find.text('BOOTSTRAP'), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Brutalist editorial portfolio renders cleanly on mobile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ARJUN P SHAJI'), findsWidgets);
    expect(find.text('MENU'), findsOneWidget);
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    expect(find.text('SELECTED WORK'), findsOneWidget);
    expect(find.text("LET'S TALK"), findsOneWidget);

    // Open mobile navigation menu sheet
    await tester.tap(find.text('MENU'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('[ NAVIGATION ]'), findsOneWidget);
    expect(find.text('01'), findsWidgets);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Footer and sections render cleanly at 768px tablet breakpoint', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ARJUN P SHAJI'), findsWidgets);
    expect(find.text('TOP ↑'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
