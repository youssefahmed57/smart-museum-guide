
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _step = 1;
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _isLoading = false;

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
        title: Text(appProvider.t('resetPasswordTitle'), style: const TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
             if (_step == 1) _buildEmailStep(appProvider),
             if (_step == 2) _buildOtpStep(appProvider),
             if (_step == 3) _buildNewPassStep(appProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep(AppProvider appProvider) {
      return Column(
          children: [
              Text(appProvider.t('enterEmailDesc'), style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('email'),
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : () async {
                    setState(() => _isLoading = true);
                    await Future.delayed(const Duration(seconds: 1));
                    setState(() { 
                        _isLoading = false; 
                        _step = 2; 
                    });
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Code sent: 1234")));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  minimumSize: const Size(double.infinity, 50)
                ),
                child: Text(appProvider.t('sendCode')),
              )
          ],
      );
  }

  Widget _buildOtpStep(AppProvider appProvider) {
      return Column(
          children: [
              Text("${appProvider.t('enterCode')} (${_emailController.text})", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              TextField(
                controller: _otpController,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  hintText: "----",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                    if (_otpController.text == "1234") {
                        setState(() => _step = 3);
                    } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appProvider.t('invalidCode'))));
                    }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  minimumSize: const Size(double.infinity, 50)
                ),
                child: Text(appProvider.t('verify')),
              )
          ],
      );
  }

  Widget _buildNewPassStep(AppProvider appProvider) {
      return Column(
          children: [
              TextField(
                controller: _newPassController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('newPassword'),
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmPassController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: appProvider.t('confirmPassword'),
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : () async {
                    if (_newPassController.text != _confirmPassController.text) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords fail")));
                        return;
                    }
                    setState(() => _isLoading = true);
                    await Future.delayed(const Duration(seconds: 1));
                    setState(() => _isLoading = false);
                    if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appProvider.t('resetSuccess'))));
                        Navigator.of(context).pop();
                    }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  minimumSize: const Size(double.infinity, 50)
                ),
                child: Text(appProvider.t('setNewPassword')),
              )
          ],
      );
  }
}
