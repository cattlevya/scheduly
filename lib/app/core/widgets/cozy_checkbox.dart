import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CozyCheckbox extends StatelessWidget {
  final bool checked;
  final VoidCallback onTap;
  final double size;

  const CozyCheckbox({
    super.key,
    required this.checked,
    required this.onTap,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: checked ? AppColors.slateBlueDeep : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: checked ? AppColors.slateBlueDeep : AppColors.slateBlueDeep,
            width: 1.8,
          ),
        ),
        child: checked
            ? Icon(Icons.check_rounded, size: size * 0.7, color: Colors.white)
            : null,
      ),
    );
  }
}
