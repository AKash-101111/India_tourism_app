import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CinematicButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isOutline;

  const CinematicButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        border: isOutline ? Border.all(color: Colors.white30) : null,
        boxShadow: isOutline
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withAlpha(77),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              text,
              style: AppTextStyles.button.copyWith(
                color: isOutline ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
