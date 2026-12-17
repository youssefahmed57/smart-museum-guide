import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// زر فاخر مضيء بتأثير توهج ذهبي
class GlowButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isOutlined;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final Widget? icon;
  final double fontSize;

  const GlowButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
    this.isOutlined = false,
    this.color,
    this.textColor,
    this.width,
    this.height = 54,
    this.borderRadius = 14,
    this.icon,
    this.fontSize = 16,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.color ?? AppColors.goldPrimary;
    final txtColor = widget.textColor ?? (widget.isOutlined ? bgColor : AppColors.bgPrimary);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: widget.width ?? double.infinity,
        height: widget.height,
        transform: Matrix4.identity()..scale(_isPressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          gradient: widget.isOutlined
              ? null
              : LinearGradient(
                  colors: [
                    bgColor,
                    bgColor.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: widget.isOutlined ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.isOutlined
              ? Border.all(color: bgColor, width: 1.5)
              : null,
          boxShadow: widget.isOutlined || widget.onTap == null
              ? null
              : [
                  BoxShadow(
                    color: bgColor.withOpacity(_isPressed ? 0.2 : 0.4),
                    blurRadius: _isPressed ? 10 : 20,
                    spreadRadius: _isPressed ? 0 : 2,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: widget.isLoading
            ? Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: txtColor,
                    strokeWidth: 2.5,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    widget.icon!,
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.text,
                    style: AppTextStyles.buttonText.copyWith(
                      color: txtColor,
                      fontSize: widget.fontSize,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// بطاقة مضيئة بحدود ذهبية
class GlowCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double glowIntensity;

  const GlowCard({
    super.key,
    required this.child,
    this.glowColor = AppColors.goldPrimary,
    this.borderRadius = 20,
    this.padding,
    this.onTap,
    this.glowIntensity = 0.3,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: glowColor.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: glowColor.withOpacity(glowIntensity),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// زر أيقونة دائري مضيء
class GlowIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final double size;
  final double padding;

  const GlowIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.color,
    this.size = 22,
    this.padding = 10,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.goldPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: c.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: c.withOpacity(0.3)),
        ),
        child: Icon(icon, color: c, size: size),
      ),
    ).animate().scale(duration: 200.ms, curve: Curves.easeOut);
  }
}
