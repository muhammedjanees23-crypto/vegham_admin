import 'package:flutter/material.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';

class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.watermark,
    required this.background,
    required this.foreground,
    required this.trend,
    this.negative = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final IconData watermark;
  final Color background;
  final Color foreground;
  final String trend;
  final bool negative;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: ColoredBox(
        color: background,
        child: SizedBox(
          height: 174,
          child: Stack(
            children: [
              Positioned(
                bottom: 18,
                right: 14,
                child: Icon(watermark, size: 65, color: foreground.withValues(alpha: .13)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: foreground, size: 34),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: AdminVisuals.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      style: text.headlineLarge?.copyWith(
                        fontSize: 31,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.7,
                      ),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Tooltip(
                        message: 'Reference-image trend (preview only)',
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: negative
                                ? const Color(0xFFFFDBDF)
                                : const Color(0xFFDDF8BE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                negative ? Icons.arrow_downward : Icons.arrow_upward,
                                size: 13,
                                color: negative ? const Color(0xFFB42330) : AdminVisuals.green,
                              ),
                              Text(
                                trend,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: negative ? const Color(0xFFB42330) : AdminVisuals.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
