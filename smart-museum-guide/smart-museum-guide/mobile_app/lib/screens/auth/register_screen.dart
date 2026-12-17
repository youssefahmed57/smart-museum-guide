import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final success = await provider.register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _phoneController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      if (success) {
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        _showError('فشل إنشاء الحساب. تأكد من البيانات أو استخدم بريداً آخر.');
      }
    } catch (e) {
      _showError('حدث خطأ. تأكد من اتصالك بالإنترنت.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildForm(),
                  const SizedBox(height: 20),
                  _buildLoginLink(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(decoration: const BoxDecoration(gradient: AppColors.splashGradient)),
        Positioned(
          top: -60,
          left: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.goldPrimary.withOpacity(0.05),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
            boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 25)],
          ),
          child: const Center(child: Text('✨', style: TextStyle(fontSize: 30))),
        ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),
        const SizedBox(height: 14),
        Text('إنشاء حساب جديد', style: AppTextStyles.goldTitle)
            .animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 6),
        Text('انضم إلى مجتمع المستكشفين', style: AppTextStyles.bodyMedium)
            .animate().fadeIn(delay: 450.ms),
      ],
    );
  }

  Widget _buildForm() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.glassWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildField(
                  _nameController,
                  'الاسم الكامل',
                  Icons.person_outlined,
                  delay: 500,
                  validator: (v) => v == null || v.isEmpty ? 'أدخل اسمك الكامل' : null,
                ),
                const SizedBox(height: 14),
                _buildField(
                  _emailController,
                  'البريد الإلكتروني',
                  Icons.email_outlined,
                  delay: 580,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'أدخل بريدك الإلكتروني';
                    if (!v.contains('@')) return 'بريد غير صالح';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _buildField(
                  _phoneController,
                  'رقم الجوال (اختياري)',
                  Icons.phone_outlined,
                  delay: 640,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _buildPasswordField(
                  _passwordController,
                  'كلمة المرور',
                  _obscurePassword,
                  () => setState(() => _obscurePassword = !_obscurePassword),
                  delay: 700,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'أدخل كلمة مرور';
                    if (v.length < 6) return 'كلمة المرور قصيرة جداً (٦ أحرف على الأقل)';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _buildPasswordField(
                  _confirmController,
                  'تأكيد كلمة المرور',
                  _obscureConfirm,
                  () => setState(() => _obscureConfirm = !_obscureConfirm),
                  delay: 760,
                  validator: (v) {
                    if (v != _passwordController.text) return 'كلمتا المرور غير متطابقتين';
                    return null;
                  },
                ),
                const SizedBox(height: 26),
                GlowButton(
                  text: 'إنشاء الحساب',
                  isLoading: _isLoading,
                  onTap: _register,
                  icon: const Icon(Icons.person_add_rounded, color: AppColors.bgPrimary, size: 20),
                ).animate().fadeIn(delay: 820.ms).slideY(begin: 0.3, end: 0),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int delay = 0,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.iconDefault, size: 20),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1, end: 0);
  }

  Widget _buildPasswordField(
    TextEditingController controller,
    String label,
    bool obscure,
    VoidCallback toggle, {
    int delay = 0,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outlined, color: AppColors.iconDefault, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: AppColors.iconDefault,
          ),
          onPressed: toggle,
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1, end: 0);
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('لديك حساب بالفعل؟ ', style: AppTextStyles.bodyMedium),
        GestureDetector(
          onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
          child: Text(
            'سجّل دخولك',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.goldPrimary,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.goldPrimary,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 900.ms);
  }
}
