import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:my_portfolio/modules/home/home_page.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
    final url = dotenv.env['SUPABASE_URL'] ?? '';
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
    if (url.isNotEmpty && anonKey.isNotEmpty) {
      await Supabase.initialize(url: url, anonKey: anonKey);
    }
  } catch (_) {
    // Graceful offline / local fallback: repository serves bundled portfolio data.
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PortfolioProvider()..loadData(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeController(),
        ),
        ChangeNotifierProvider(
          create: (_) => HapticsController(),
        ),
      ],
      child: const PortfolioApp(),
    ),
  );
}

class _PortfolioScrollBehavior extends MaterialScrollBehavior {
  const _PortfolioScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeController?, ThemeMode>(
      (c) => c?.mode ?? ThemeMode.dark,
    );
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return MaterialApp(
      title: 'Arjun P Shaji',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _PortfolioScrollBehavior(),
      theme: getLightTheme(),
      darkTheme: getDarkTheme(),
      themeMode: themeMode,
      themeAnimationDuration: reducedMotion ? Duration.zero : MotionTokens.themeFlip,
      themeAnimationCurve: MotionTokens.easeOutQuintic,
      home: const HomePage(),
    );
  }
}
