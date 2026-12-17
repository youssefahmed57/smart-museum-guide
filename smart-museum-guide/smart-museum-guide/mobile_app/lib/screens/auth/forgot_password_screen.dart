import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  Future<void> _sendReset() async {
    if (_emailController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    if (mounted) setState(() { _isLoading = false; _emailSent = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: AppColors.splashGradient)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // زر الرجوع
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.bgSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: const Icon(Icons.arrow_forward_ios, color: AppColors.textPrimary, size: 18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // الأيقونة
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldSoft,
                      border: Border.all(color: AppColors.goldPrimary.withOpacity(0.4), width: 2),
                    ),
                    child: const Center(child: Text('🔐', style: TextStyle(fontSize: 36))),
                  ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 24),

                  Text(
                    _emailSent ? 'تم الإرسال! ✅' : 'نسيت كلمة المرور؟',
                    style: AppTextStyles.headlineLarge,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 10),

                  Text(
                    _emailSent
                        ? 'تحقق من بريدك الإلكتروني واتبع التعليمات لإعادة تعيين كلمة المرور'
                        : 'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 450.ms),

                  const SizedBox(height: 40),

                  if (!_emailSent) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.glassWhite,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
                                decoration: const InputDecoration(
                                  labelText: 'البريد الإلكتروني',
                                  prefixIcon: Icon(Icons.email_outlined, color: AppColors.iconDefault, size: 20),
                                ),
                              ),
                              const SizedBox(height: 24),
                              GlowButton(
                                text: 'إرسال رابط الاستعادة',
                                isLoading: _isLoading,
                                onTap: _sendReset,
                                icon: const Icon(Icons.send_rounded, color: AppColors.bgPrimary, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
                  ] else ...[
                    GlowButton(
                      text: 'العودة لتسجيل الدخول',
                      onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
                    ).animate().fadeIn(delay: 300.ms).scale(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
