import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'mock_data.dart';
import 'models.dart';
import 'widgets/floating_ai_agent.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const SmartMuseumApp(),
    ),
  );
}

class SmartMuseumApp extends StatelessWidget {
  const SmartMuseumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          title: 'Smart Museum Guide',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFFD4AF37), // Gold
            scaffoldBackgroundColor: const Color(0xFF1A1A1A), // Dark Background
            fontFamily: appProvider.language == Language.ar ? 'Cairo' : 'PlayfairDisplay', // Dynamic Font
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFD4AF37),
              secondary: Color(0xFFD4AF37),
              surface: Color(0xFF2A2A2A),
              onSurface: Color(0xFFF5F5F0), // Cream Text
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                titleTextStyle: TextStyle(color: Color(0xFFD4AF37), fontSize: 24, fontWeight: FontWeight.bold) // Gold Headers
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold)
                )
            )
          ),
          // Force dark mode for premium feel as per PRD preference, or allow toggle but default to this style
          themeMode: ThemeMode.dark,
          locale: appProvider.language == Language.ar ? const Locale('ar') : const Locale('en'),
          home: const SplashScreen(),
          builder: (context, child) {
              return Stack(
                  children: [
                      if (child != null) child,
                      if (appProvider.currentUser != null) 
                          const FloatingAIAgent()
                  ],
              );
          },
        );
      },
    );
  }
}
