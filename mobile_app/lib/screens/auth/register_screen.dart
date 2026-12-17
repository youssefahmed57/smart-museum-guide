
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                appProvider.t('register'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 48),
              
              // Name
              TextField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('name'),
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              // Email
              TextField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('email'),
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              // Password
              TextField(
                controller: _passwordController,
                obscureText: !_showPassword,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('password'),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              
              // Button
              ElevatedButton(
                onPressed: _isLoading ? null : () async {
                  setState(() => _isLoading = true);
                  // Mock Registration
                  await Future.delayed(const Duration(seconds: 1));
                  appProvider.register(
                    _nameController.text, 
                    _emailController.text, 
                    _passwordController.text
                  );
                  setState(() => _isLoading = false);

                  if (mounted) {
                    // Navigate to Home or Login? AppProvider.register mocks login too usually in this app
                    // But let's follow flow: Register -> Login or Register -> Home
                    // React app: setUsers -> setCurrentUser -> isLoggedIn=true. So it logs in directly.
                    // We need to navigate to Home.
                    // But `appProvider.register` should set currentUser.
                    if (appProvider.isLoggedIn) {
                         Navigator.of(context).popUntil((route) => route.isFirst);
                         Navigator.of(context).pushReplacementNamed('/'); // or use home screen widget
                         // Since we don't have named routes setup fully yet in main, we assume LoginScreen was replaced by Home.
                         // But here we might be pushed from Login. 
                         // Let's just pop all and prompt login or go home.
                         // For now, let's pop to login then to home.
                         // Actually, mimicking `handleRegister` in React: it sets logged in.
                         // So we should go to Home.
                         // But we are typically navigationg from Login -> Register.
                         // So we pushReplacement to Home.
                         // Wait, we need to import HomeScreen.
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.black)
                  : Text(appProvider.t('register'), style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                    Text(appProvider.t('alreadyHaveAccount'), style: TextStyle(color: Colors.grey)),
                    TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(appProvider.t('login'))
                    )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
