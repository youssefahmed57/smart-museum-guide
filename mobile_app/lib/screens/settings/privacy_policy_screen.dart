import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Privacy Policy", style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Theme.of(context).primaryColor)),
            const SizedBox(height: 16),
            const Text(
              "Your privacy is important to us. This policy explains how we handle your data.\n\n"
              "1. Data Collection\nWe collect minimal data to improve your experience (e.g., your name for the profile).\n\n"
              "2. Camera Usage\nThe camera is used solely for the purpose of scanning QR codes and artifacts. No images are stored on our servers.\n\n"
              "3. Location\nWe use your location to show nearby museums. This data is not shared with third parties.\n\n"
              "4. Security\nWe use industry-standard security measures to protect your information.",
              style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
