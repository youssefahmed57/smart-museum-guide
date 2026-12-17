import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/app_provider.dart';
import 'core/providers/tour_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/museums/museums_list_screen.dart';
import 'screens/museums/museum_details_screen.dart';
import 'screens/booking/booking_screen.dart';
import 'screens/booking/my_bookings_screen.dart';
import 'screens/booking/welcome_screen.dart';
import 'screens/tour/tour_started_screen.dart';
import 'screens/tour/tour_interactive_screen.dart';
import 'screens/tour/achievements_screen.dart';
import 'screens/tour/tour_completion_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/help_screen.dart';
import 'screens/settings/privacy_policy_screen.dart';
import 'screens/scanner/scanner_screen.dart';
import 'models.dart';
import 'screens/artifacts/artifact_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // إعداد شريط الحالة للتصميم السينمائي
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.bgPrimary,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // قفل الشاشة في الوضع العمودي
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => TourProvider()),
      ],
      child: const SmartMuseumApp(),
    ),
  );
}

class SmartMuseumApp extends StatelessWidget {
  const SmartMuseumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المتحف الذكي',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,

      // ─── دعم RTL الكامل ───────────────────
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [
        Locale('ar', 'EG'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },

      // ─── Routes ───────────────────────────
      initialRoute: '/splash',
      routes: {
        '/splash': (ctx) => const SplashScreen(),
        '/onboarding': (ctx) => const OnboardingScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/register': (ctx) => const RegisterScreen(),
        '/forgot-password': (ctx) => const ForgotPasswordScreen(),
        '/home': (ctx) => const HomeScreen(),
        '/museums': (ctx) => const MuseumsListScreen(),
        '/my-tickets': (ctx) => const MyBookingsScreen(),
        '/welcome': (ctx) => const WelcomeScreen(),
        '/achievements': (ctx) => const AchievementsScreen(),
        '/profile': (ctx) => const ProfileScreen(),
        '/settings': (ctx) => const SettingsScreen(),
        '/help': (ctx) => const HelpScreen(),
        '/privacy': (ctx) => const PrivacyPolicyScreen(),
        '/scanner': (ctx) => const ScannerScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/museum-details':
            final museumId = settings.arguments as String;
            return _fadeRoute(MuseumDetailsScreen(museumId: museumId));
          case '/booking':
            final museumId = settings.arguments as String;
            return _fadeRoute(BookingScreen(museumId: museumId));
          case '/tour-started':
            final args = settings.arguments as Map<String, dynamic>;
            return _fadeRoute(TourStartedScreen(
              museumId: args['museumId'] as String,
              museumName: args['museumName'] as String,
            ));
          case '/tour-interactive':
            final args = settings.arguments as Map<String, dynamic>;
            return _slideRoute(TourInteractiveScreen(
              museumId: args['museumId'] as String,
              museumName: args['museumName'] as String,
            ));
          case '/tour-completion':
            return _scaleRoute(const TourCompletionScreen());
          case '/artifact':
            final artifact = settings.arguments as Artifact;
            return _slideRoute(ArtifactDetailsScreen(artifact: artifact));
          default:
            return null;
        }
      },
    );
  }

  // ─── Custom Route Transitions ─────────────
  static PageRoute _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static PageRoute _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  static PageRoute _scaleRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween<double>(begin: 0.8, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack));
        return ScaleTransition(
          scale: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}
