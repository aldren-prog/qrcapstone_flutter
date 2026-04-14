import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Logo: white tile + green circle + shield + cross (prototype, no image asset).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 24,
      height: size + 24,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: AppColors.primaryGreen,
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: size * 0.58,
              ),
              Icon(
                Icons.add_rounded,
                color: AppColors.primaryGreen,
                size: size * 0.26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smaller mark for app bars: green rounded square + shield + cross.
class CompactBrandMark extends StatelessWidget {
  const CompactBrandMark({super.key, this.side = 44});

  final double side;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: side * 0.58,
          ),
          Icon(
            Icons.add_rounded,
            color: AppColors.primaryGreen,
            size: side * 0.26,
          ),
        ],
      ),
    );
  }
}
