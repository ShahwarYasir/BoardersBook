import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isOutlined;
  final double height;
  final double? width;
  final double radius;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isOutlined = false,
    this.height = 54,
    this.width,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: Material(
        color: isOutlined ? Colors.transparent : AppColors.navy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: isOutlined
              ? const BorderSide(color: AppColors.navy, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(radius),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isOutlined ? AppColors.navy : AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
