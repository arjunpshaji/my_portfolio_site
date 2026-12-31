import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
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
    expect(find.text('LAZY GAMES'), findsWidgets);
    // Ensure project slab contents actually have positive rendered height
    expect(
      tester.getSize(find.text('PDF INVOICE GENERATOR')).height,
      greaterThan(10),
    );
    expect(
      tester.getSize(find.text('SIMPLYDATE').first).height,
      greaterThan(10),
    );
    expect(
      tester.getSize(find.text('LAZY GAMES').first).height,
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

  testWidgets('SmoothWheelScroll glides slowly instead of jumping instantly', (
    WidgetTester tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            physics: const ClampingScrollPhysics(),
            child: SmoothWheelScroll(
              controller: controller,
              child: const SizedBox(width: 400, height: 3000),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(controller.offset, 0.0);

    // Send a 200px mouse wheel signal at center of screen
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(200, 300),
        scrollDelta: Offset(0, 200),
      ),
    );
    // Right after 1 frame (16ms), offset must NOT have jumped straight to 200px
    await tester.pump(const Duration(milliseconds: 16));
    final earlyOffset = controller.offset;
    expect(earlyOffset, greaterThan(0.0));
    expect(earlyOffset, lessThan(40.0));

    // Mid-glide (250ms): noticeably progressed, still gliding smoothly
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final midOffset = controller.offset;
    expect(midOffset, greaterThan(earlyOffset + 30.0));
    expect(midOffset, lessThan(165.0));

    // After ~1.4s total: settled near damped target (200 * 0.85 = 170px)
    for (var i = 0; i < 75; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(controller.offset, closeTo(170.0, 2.0));
  });
}
