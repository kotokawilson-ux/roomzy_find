import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_service.dart';

/// ─────────────────────────────────────────────────────────
/// APP ENTRY POINT
/// ─────────────────────────────────────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _configureSystemUI();

  // Initialize authentication session
  final authService = AuthService();
  await authService.loadSession();

  runApp(
    ChangeNotifierProvider<AuthService>.value(
      value: authService,
      child: const RoomzyFindApp(),
    ),
  );
}

/// Configure device orientation + system UI style
Future<void> _configureSystemUI() async {
  // Allow portrait + landscape for better tablet/desktop experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
}

/// ─────────────────────────────────────────────────────────
/// ROOT APPLICATION
/// ─────────────────────────────────────────────────────────
class RoomzyFindApp extends StatelessWidget {
  const RoomzyFindApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      /// Themes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      /// Routing
      routerConfig: AppRouter.router(authService),

      /// Global builders
      builder: (context, child) {
        return ResponsiveBreakpoints.builder(
          child: ScrollConfiguration(
            behavior: const AppScrollBehavior(),
            child: child!,
          ),
          breakpoints: const [
            Breakpoint(start: 0, end: 450, name: MOBILE),
            Breakpoint(start: 451, end: 820, name: TABLET),
            Breakpoint(start: 821, end: 1440, name: DESKTOP),
            Breakpoint(start: 1441, end: double.infinity, name: '4K'),
          ],
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────
/// GLOBAL SCROLL BEHAVIOR
/// Enables smooth scrolling across
/// Web • Desktop • Mobile
/// ─────────────────────────────────────────────────────────
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  /// Allow mouse + touch dragging
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  /// Bouncy scrolling everywhere
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  /// Always show scrollbars (especially useful on Web/Desktop)
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return Scrollbar(
      controller: details.controller,
      thumbVisibility: true,
      thickness: 5,
      radius: const Radius.circular(10),
      child: child,
    );
  }
}
