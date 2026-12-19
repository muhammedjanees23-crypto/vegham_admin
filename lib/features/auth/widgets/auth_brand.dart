import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key, this.onDark = false, this.compact = false});

  final bool onDark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = onDark ? Colors.white : AppColors.darkGreen;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 42 : 48,
          height: compact ? 42 : 48,
          decoration: BoxDecoration(
            color: onDark ? AppColors.accent : AppColors.darkGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.local_shipping_outlined,
            color: onDark ? AppColors.darkGreen : Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'vegham.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: foreground,
                    height: 1,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'DELIVERY',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: 0.75),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: AppColors.darkGreen,
        child: Stack(
          children: [
            Positioned(
              right: -180,
              top: -160,
              child: _ring(420),
            ),
            Positioned(
              right: -230,
              bottom: -220,
              child: _ring(580),
            ),
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthBrand(onDark: true),
                  const Spacer(),
                  Text(
                    'Manage your shops.\nMove business forward.',
                    style: text.displayLarge?.copyWith(
                      fontSize: 38,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Approve registrations, oversee products and keep your delivery network organized.',
                    style: text.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 36),
                  const _FeatureLine(Icons.storefront_outlined, 'Shop management'),
                  const SizedBox(height: 16),
                  const _FeatureLine(Icons.inventory_2_outlined, 'Product oversight'),
                  const SizedBox(height: 16),
                  const _FeatureLine(Icons.verified_user_outlined, 'Admin access only'),
                  const Spacer(),
                  Text(
                    'Operations workspace',
                    style: text.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.16),
            width: 58,
          ),
        ),
      );
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withValues(alpha: 0.10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      );
}
