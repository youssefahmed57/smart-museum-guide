
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';
import 'onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    // Simulate check
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    
    // Logic: Always show Onboarding for Demo purposes if not logged in.
    // In real app, check SharedPreferences 'seenOnboarding'.
    
    if (appProvider.isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen())
      );
    } else {
        // Navigate to Onboarding instead of Login
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen())
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
          fit: StackFit.expand,
          children: [
              Image.asset(
                  'assets/images/splash_bg.png', 
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.7),
                  colorBlendMode: BlendMode.darken,
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     // Logo
                     Icon(Icons.museum, size: 80, color: Theme.of(context).primaryColor),
                     const SizedBox(height: 20),
                     Text(
                       "Smart Museum Guide",
                       style: TextStyle(
                         color: Theme.of(context).primaryColor,
                         fontSize: 24,
                         fontWeight: FontWeight.bold,
                         letterSpacing: 1.5
                       ),
                     ),
                     const SizedBox(height: 10),
                     const Text(
                         "Your AI Companion for Ancient History",
                         style: TextStyle(color: Colors.white70)
                     ),
                     const SizedBox(height: 40),
                     CircularProgressIndicator(color: Theme.of(context).primaryColor)
                  ],
                ),
              ),
          ],
      ),
    );
  }
}
