import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/theme/app_tokens.dart';

/// Panel navy bergradasi dengan lengkung dekoratif, dipakai untuk area utama.
class BrandPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final bool elevated;
  final VoidCallback? onTap;

  const BrandPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius,
    this.elevated = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: borderRadius ?? BorderRadius.circular(24),
        boxShadow: elevated ? AppShadows.raised : null,
      ),
      child: Stack(
        children: [
          const Positioned(right: -70, top: -80, child: BrandRing(size: 220, alpha: 0.05)),
          const Positioned(right: 30, bottom: -110, child: BrandRing(size: 180, alpha: 0.035)),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: double.infinity,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lingkaran dekoratif samar di atas latar navy.
class BrandRing extends StatelessWidget {
  final double size;
  final double alpha;

  const BrandRing({super.key, required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: alpha), width: size / 8),
      ),
    );
  }
}

/// Avatar inisial di atas [BrandPanel].
class BrandAvatar extends StatelessWidget {
  final String initial;
  final double size;

  const BrandAvatar({super.key, required this.initial, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 3),
      ),
      child: Text(
        initial,
        style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
      ),
    );
  }
}
